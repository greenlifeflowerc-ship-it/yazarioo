const { v4: uuidv4 } = require('uuid');

class Bot {
    constructor(room) {
        this.room = room;
        this.id = 'bot-' + uuidv4();
        this.name = 'Bot ' + Math.floor(Math.random() * 100);
        this.skinId = null;
        this.cells = [{
            id: uuidv4(),
            x: Math.random() * 14142,
            y: Math.random() * 14142,
            mass: 20,
            color: Math.floor(Math.random() * 0xFFFFFF)
        }];
        this.targetDir = { x: 0, y: 0 };
        this.score = 20;
        this.state = 'idle';
        this.stateTimer = 0;
    }

    update(dt) {
        this.stateTimer -= dt;
        if (this.stateTimer <= 0) {
            this.decideState();
        }

        // Simple AI: Move towards nearest pellet
        let nearestPellet = null;
        let minDist = 500;
        const center = this.getCenter();

        this.room.pellets.forEach(p => {
            const d = this.dist(center, p);
            if (d < minDist) {
                minDist = d;
                nearestPellet = p;
            }
        });

        if (nearestPellet) {
            const dx = nearestPellet.x - center.x;
            const dy = nearestPellet.y - center.y;
            const mag = Math.sqrt(dx*dx + dy*dy);
            this.targetDir = { x: dx/mag, y: dy/mag };
        } else {
            // Random wander
            if (this.stateTimer <= 0) {
                const angle = Math.random() * Math.PI * 2;
                this.targetDir = { x: Math.cos(angle), y: Math.sin(angle) };
                this.stateTimer = 2000;
            }
        }
    }

    decideState() {
        this.stateTimer = 1000 + Math.random() * 2000;
    }

    getCenter() {
        let x = 0, y = 0, m = 0;
        this.cells.forEach(c => {
            x += c.x * c.mass;
            y += c.y * c.mass;
            m += c.mass;
        });
        return { x: x / m, y: y / m };
    }

    dist(p1, p2) {
        return Math.sqrt(Math.pow(p1.x - p2.x, 2) + Math.pow(p1.y - p2.y, 2));
    }
}

module.exports = Bot;
