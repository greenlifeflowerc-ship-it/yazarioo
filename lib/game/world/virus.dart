import 'dart:math';
import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flame/effects.dart';
import 'package:flame/particles.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/material.dart';
import '../../utils/constants.dart';
import '../agario_game.dart';
import 'player_cell.dart';

class Virus extends PositionComponent with HasGameRef<AgarIoGame>, CollisionCallbacks {
  int massStored = 0;
  double _rotationAngle = 0;
  static const double baseRadius = VIRUS_RADIUS; // 100.0
  static const double spikeHeight = 28.0;
  static const double spikeBaseWidth = 24.0;
  static const int spikesCount = 12;

  Virus({required Vector2 position})
      : super(
          position: position,
          size: Vector2.all(baseRadius * 2),
          anchor: Anchor.center,
        );

  @override
  void onMount() {
    super.onMount();
    add(CircleHitbox());
  }

  @override
  void update(double dt) {
    super.update(dt);
    // Spike slow rotation: complete 360° in 30 seconds
    _rotationAngle += (2 * pi / 30) * dt;
  }

  @override
  void render(Canvas canvas) {
    final center = Offset(baseRadius, baseRadius);
    
    // Colors: #33CC33 fill, #22AA22 border
    final paint = Paint()
      ..color = const Color(0xFF33CC33)
      ..style = PaintingStyle.fill;
    
    final borderPaint = Paint()
      ..color = const Color(0xFF22AA22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0;

    // Draw spikes
    final path = Path();
    for (int i = 0; i < spikesCount; i++) {
      double angle = _rotationAngle + (i * 2 * pi / spikesCount);
      
      // Tip of the spike (radius 128)
      double tx = baseRadius + (baseRadius + spikeHeight) * cos(angle);
      double ty = baseRadius + (baseRadius + spikeHeight) * sin(angle);
      
      // Base points (approximated for 24 width)
      double halfWidthAngle = asin((spikeBaseWidth / 2) / baseRadius);
      
      double bx1 = baseRadius + baseRadius * cos(angle - halfWidthAngle);
      double by1 = baseRadius + baseRadius * sin(angle - halfWidthAngle);
      
      double bx2 = baseRadius + baseRadius * cos(angle + halfWidthAngle);
      double by2 = baseRadius + baseRadius * sin(angle + halfWidthAngle);

      if (i == 0) path.moveTo(bx1, by1);
      path.lineTo(tx, ty);
      path.lineTo(bx2, by2);
      path.lineTo(bx1, by1);
    }
    path.close();

    // Body: filled circle
    canvas.drawCircle(center, baseRadius, paint);
    canvas.drawPath(path, paint);
    canvas.drawCircle(center, baseRadius, borderPaint);
    canvas.drawPath(path, borderPaint);

    // Inner shine: white circle at center, radius 20, opacity 0.15
    final shinePaint = Paint()..color = Colors.white.withOpacity(0.15);
    canvas.drawCircle(center, 20, shinePaint);
  }

  void consumeEjectedMass(Vector2 direction) {
    massStored += 12; // EJECT_MASS
    if (massStored >= 7 * 12) {
      split(direction);
      massStored = 0;
    }
  }

  void split(Vector2 direction) {
    final launchDir = direction.length > 0 ? direction : Vector2(1, 0);
    final spawnPos = position + launchDir * (baseRadius * 2);
    
    final newVirus = Virus(position: spawnPos);
    gameRef.gameWorld.add(newVirus);
    gameRef.gameWorld.viruses.add(newVirus);
    
    FlameAudio.play('sounds/virus_split.mp3', volume: 0.5);
  }

  void burstEffect() {
    // 16 green particles shoot outward at 400 units/sec, r=8, fades over 600ms
    final particleSystem = ParticleSystemComponent(
      particle: Particle.generate(
        count: 16,
        lifespan: 0.6,
        generator: (i) {
          final angle = (i * 2 * pi) / 16;
          final direction = Vector2(cos(angle), sin(angle));
          return MovingParticle(
            from: Vector2.zero(),
            to: direction * 400 * 0.6,
            child: OpacityParticle(
              child: CircleParticle(
                radius: 8.0,
                paint: Paint()..color = const Color(0xFF33CC33),
              ),
            ),
          );
        },
      ),
      position: position.clone(),
    );
    gameRef.add(particleSystem);
    FlameAudio.play('sounds/virus_pop.mp3', volume: 0.6);
  }

  void popCell(PlayerCell cell) {
    final currentPieces = cell.myCells.length;
    final maxNewPieces = 16 - currentPieces;
    if (maxNewPieces <= 0) return;

    final cellMass = cell.mass;
    int piecesToCreate = (cellMass / 20).floor().clamp(2, maxNewPieces);
    double pieceMass = cellMass / (piecesToCreate + 1);
    
    cell.mass = pieceMass;

    for (int i = 0; i < piecesToCreate; i++) {
      double angle = (2 * pi / piecesToCreate) * i;
      Vector2 burstDir = Vector2(cos(angle), sin(angle));
      
      final piece = PlayerCell(
        position: cell.position.clone(),
        mass: pieceMass,
        color: cell.color,
        name: cell.name,
        splitGroup: cell.splitGroup,
        myCells: cell.myCells,
      );
      
      piece.velocity = burstDir * 400;
      piece.mergeTimer = 30 + (pieceMass * 0.02);
      
      gameRef.gameWorld.addCell(piece);
    }

    burstEffect();
  }
}
