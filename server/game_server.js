const { WebSocketServer } = require('ws');
const { v4: uuidv4 } = require('uuid');
const roomManager = require('./room_manager');

const PORT = 8080;
const MAP_SIZE = 14142;
const GRID_SIZE = 200;
const CELL_SIZE = MAP_SIZE / GRID_SIZE;

class GameRoom {
    constructor(id, mode = 'ffa') {
        this.id = id;
        this.mode = mode;
        this.players = new Map(); // id -> player object
        this.pellets = new Map();
        this.viruses = [];
        this.maxPlayers = mode === 'br' ? 20 : 50;
        this.tickCount = 0;

        this.initMap();
        this.startLoop();
    }

    initMap() {
        // Spawn initial pellets
        for (let i = 0; i < 2000; i++) {
            this.spawnPellet();
        }
        // Spawn viruses
        for (let i = 0; i < 50; i++) {
            this.viruses.push({
                id: uuidv4(),
                x: Math.random() * MAP_SIZE,
                y: Math.random() * MAP_SIZE,
                mass: 100
            });
        }
    }

    spawnPellet() {
        const id = uuidv4();
        this.pellets.set(id, {
            id,
            x: Math.random() * MAP_SIZE,
            y: Math.random() * MAP_SIZE,
            color: Math.floor(Math.random() * 0xFFFFFF)
        });
    }

    addPlayer(ws, name, skinId) {
        const id = uuidv4();
        const player = {
            id,
            ws,
            name,
            skinId,
            cells: [{
                id: uuidv4(),
                x: Math.random() * MAP_SIZE,
                y: Math.random() * MAP_SIZE,
                mass: 20,
                color: Math.floor(Math.random() * 0xFFFFFF)
            }],
            targetDir: { x: 0, y: 0 },
            score: 20
        };
        this.players.set(id, player);

        ws.on('message', (msg) => {
            try {
                const data = JSON.parse(msg);
                this.handleInput(id, data);
            } catch (e) {}
        });

        ws.on('close', () => this.players.delete(id));

        return id;
    }

    handleInput(playerId, data) {
        const player = this.players.get(playerId);
        if (!player) return;

        switch (data.type) {
            case 'move':
                player.targetDir = data.payload;
                break;
            case 'split':
                this.handleSplit(player);
                break;
            case 'eject':
                this.handleEject(player);
                break;
        }
    }

    handleSplit(player) {
        // Implementation of split logic
    }

    handleEject(player) {
        // Implementation of eject logic
    }

    startLoop() {
        this.interval = setInterval(() => this.tick(), 33);
    }

    tick() {
        this.tickCount++;

        // 1. Move players
        this.players.forEach(player => {
            player.cells.forEach(cell => {
                const speed = 2.2 * Math.pow(cell.mass, -0.439) * 130;
                cell.x += player.targetDir.x * speed * 0.033;
                cell.y += player.targetDir.y * speed * 0.033;

                // Bounds
                cell.x = Math.max(0, Math.min(MAP_SIZE, cell.x));
                cell.y = Math.max(0, Math.min(MAP_SIZE, cell.y));
            });

            // Update score
            player.score = player.cells.reduce((sum, c) => sum + c.mass, 0);
        });

        // 2. Simple Collision (Pellets)
        this.players.forEach(player => {
            player.cells.forEach(cell => {
                const radius = Math.sqrt(cell.mass / Math.PI) * 10;
                // Optimization: normally use spatial hash here
                this.pellets.forEach((p, pId) => {
                    const dx = cell.x - p.x;
                    const dy = cell.y - p.y;
                    if (dx*dx + dy*dy < radius*radius) {
                        cell.mass += 1;
                        this.pellets.delete(pId);
                        this.spawnPellet();
                    }
                });
            });
        });

        // 3. Broadcast World Update
        this.players.forEach(player => {
            const visibleState = this.getVisibleState(player);
            player.ws.send(JSON.stringify({
                type: 'worldUpdate',
                payload: visibleState
            }));
        });

        // 4. Broadcast Leaderboard
        if (this.tickCount % 15 === 0) {
            const lb = this.getLeaderboard();
            this.players.forEach(player => {
                player.ws.send(JSON.stringify({
                    type: 'leaderboard',
                    payload: { entries: lb }
                }));
            });
        }
    }

    getVisibleState(player) {
        // Filter entities within 1000 units of player's center of mass
        const center = this.getPlayerCenter(player);
        const cells = [];
        this.players.forEach(p => {
            p.cells.forEach(c => {
                if (this.dist(center, c) < 2000) {
                    cells.push({
                        id: c.id,
                        x: c.x, y: c.y,
                        mass: c.mass,
                        color: c.color,
                        name: p.name,
                        skinId: p.skinId
                    });
                }
            });
        });

        const pellets = [];
        this.pellets.forEach(p => {
            if (this.dist(center, p) < 1500) {
                pellets.push(p);
            }
        });

        return { cells, pellets };
    }

    getPlayerCenter(player) {
        let x = 0, y = 0, m = 0;
        player.cells.forEach(c => {
            x += c.x * c.mass;
            y += c.y * c.mass;
            m += c.mass;
        });
        return { x: x / m, y: y / m };
    }

    dist(p1, p2) {
        return Math.sqrt(Math.pow(p1.x - p2.x, 2) + Math.pow(p1.y - p2.y, 2));
    }

    getLeaderboard() {
        return Array.from(this.players.values())
            .sort((a, b) => b.score - a.score)
            .slice(0, 10)
            .map(p => ({ name: p.name, mass: p.score }));
    }
}

const wss = new WebSocketServer({ port: PORT });
const room = new GameRoom('default-ffa');

wss.on('connection', (ws) => {
    ws.on('message', (msg) => {
        try {
            const data = JSON.parse(msg);

            // Handle Party Room Logic
            if (data.type === 'CREATE_ROOM') {
                const player = { id: uuidv4(), ws, name: data.payload.name, isReady: false };
                const room = roomManager.createPartyRoom(data.payload.code, data.payload.config, player);
                ws.send(JSON.stringify({ type: 'ROOM_CREATED', payload: room }));
            }

            if (data.type === 'JOIN_ROOM') {
                const player = { id: uuidv4(), ws, name: data.payload.name, isReady: false };
                const result = roomManager.joinRoom(data.payload.code, player);
                if (result.error) {
                    ws.send(JSON.stringify({ type: 'ERROR', payload: result.error }));
                } else {
                    ws.send(JSON.stringify({ type: 'JOIN_SUCCESS', payload: result.room }));
                    roomManager.broadcastToRoom(data.payload.code, { type: 'PLAYER_JOINED', payload: player });
                }
            }

            if (data.type === 'TOGGLE_READY') {
                const code = roomManager.playerToRoom.get(data.payload.playerId);
                const room = roomManager.getRoom(code);
                if (room) {
                    const player = room.players.find(p => p.id === data.payload.playerId);
                    if (player) {
                        player.isReady = !player.isReady;
                        roomManager.broadcastToRoom(code, { type: 'PLAYER_READY_UPDATE', payload: { playerId: player.id, isReady: player.isReady } });
                    }
                }
            }

            if (data.type === 'START_PARTY_GAME') {
                const code = roomManager.playerToRoom.get(data.payload.playerId);
                const room = roomManager.getRoom(code);
                if (room && room.hostId === data.payload.playerId) {
                    room.status = 'playing';
                    roomManager.broadcastToRoom(code, { type: 'GAME_STARTING' });
                    // Transition room to active GameRoom instance logic would go here
                }
            }

            // Standard FFA Join
            if (data.type === 'join') {
                room.addPlayer(ws, data.payload.name, data.payload.skinId);
            }
        } catch (e) {
            console.error(e);
        }
    });

    ws.on('close', () => {
        // Find player in roomManager and leave
        // This requires tracking WS to player mapping
    });
});

setInterval(() => roomManager.cleanupIdleRooms(), 60000);
