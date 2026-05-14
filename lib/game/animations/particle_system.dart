import 'dart:math';
import 'dart:ui';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';

class GameParticle {
  Vector2 position = Vector2.zero();
  Vector2 velocity = Vector2.zero();
  double opacity = 1.0;
  double scale = 1.0;
  double lifeTime = 0.0;
  Color color = Colors.white;
  bool active = false;

  void update(double dt) {
    if (!active) return;
    
    position.add(velocity * dt);
    velocity.multiply(Vector2.all(0.92)); // Deceleration
    
    lifeTime -= dt;
    if (lifeTime <= 0) {
      active = false;
      return;
    }

    // Fade and shrink
    opacity = (lifeTime / 0.6).clamp(0.0, 1.0);
    scale = 0.5 + (opacity * 0.5);
  }

  void render(Canvas canvas) {
    if (!active) return;
    
    final paint = Paint()
      ..color = color.withOpacity(opacity)
      ..style = PaintingStyle.fill;
    
    canvas.drawCircle(Offset(position.x, position.y), 8.0 * scale, paint);
  }
}

class ParticleSystem extends Component {
  static const int MAX_PARTICLES = 500;
  final List<GameParticle> _pool = List.generate(MAX_PARTICLES, (_) => GameParticle());
  final Random _random = Random();

  void spawnVirusPop(Vector2 position) {
    for (int i = 0; i < 16; i++) {
      final particle = _getNextAvailable();
      if (particle == null) break;

      particle.active = true;
      particle.position.setFrom(position);
      particle.color = const Color(0xFF33CC33);
      particle.lifeTime = 0.6;
      
      double angle = _random.nextDouble() * 2 * pi;
      double speed = 300 + _random.nextDouble() * 200;
      particle.velocity.setValues(cos(angle) * speed, sin(angle) * speed);
    }
  }

  GameParticle? _getNextAvailable() {
    for (var p in _pool) {
      if (!p.active) return p;
    }
    return null;
  }

  @override
  void update(double dt) {
    for (var p in _pool) {
      if (p.active) p.update(dt);
    }
  }

  @override
  void render(Canvas canvas) {
    for (var p in _pool) {
      if (p.active) p.render(canvas);
    }
  }
}

class FloatingText extends PositionComponent {
  final String text;
  final Color color;
  double lifeTime = 1.0;

  FloatingText({
    required this.text,
    required Vector2 position,
    this.color = Colors.white,
  }) : super(position: position);

  @override
  void update(double dt) {
    lifeTime -= dt;
    if (lifeTime <= 0) {
      removeFromParent();
      return;
    }

    position.y -= 40 * dt;
    
    if (lifeTime < 0.4) {
      // Fade out in last 0.4s
    }
  }

  @override
  void render(Canvas canvas) {
    double opacity = lifeTime > 0.4 ? 1.0 : lifeTime / 0.4;
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color.withOpacity(opacity.clamp(0.0, 1.0)),
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(-textPainter.width / 2, -textPainter.height / 2));
  }
}
