const { v4: uuidv4 } = require('uuid');

class RoomManager {
    constructor() {
        this.rooms = new Map(); // code -> room
        this.playerToRoom = new Map(); // playerId -> roomCode
    }

    createPartyRoom(code, config, host) {
        // config includes: subMode, botCount, mapSize, allowJoinAfterStart
        const room = {
            code,
            hostId: host.id,
            players: [host],
            config: config,
            status: 'lobby',
            createdAt: Date.now(),
            lastActivity: Date.now()
        };
        this.rooms.set(code, room);
        this.playerToRoom.set(host.id, code);
        return room;
    }

    getRoom(code) {
        return this.rooms.get(code);
    }

    joinRoom(code, player) {
        const room = this.rooms.get(code);
        if (!room) return { error: 'Room not found' };
        if (room.status === 'playing' && !room.config.allowJoinAfterStart) return { error: 'Game already started' };
        if (room.players.length >= 20) return { error: 'Room full' };

        room.players.push(player);
        this.playerToRoom.set(player.id, code);
        room.lastActivity = Date.now();
        return { room };
    }

    leaveRoom(playerId) {
        const code = this.playerToRoom.get(playerId);
        if (!code) return;

        const room = this.rooms.get(code);
        if (room) {
            room.players = room.players.filter(p => p.id !== playerId);
            this.playerToRoom.delete(playerId);
            room.lastActivity = Date.now();

            if (room.players.length === 0) {
                this.rooms.delete(code);
            } else if (room.hostId === playerId) {
                room.hostId = room.players[0].id; // Reassign host
            }
        }
    }

    broadcastToRoom(code, data) {
        const room = this.rooms.get(code);
        if (!room) return;
        room.players.forEach(p => {
            if (p.ws && p.ws.readyState === 1) {
                p.ws.send(JSON.stringify(data));
            }
        });
    }

    cleanupIdleRooms() {
        const now = Date.now();
        const expiry = 10 * 60 * 1000; // 10 minutes
        for (const [code, room] of this.rooms.entries()) {
            if (now - room.lastActivity > expiry) {
                this.rooms.delete(code);
            }
        }
    }
}

module.exports = new RoomManager();
