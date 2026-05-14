import 'dart:math';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';
import '../../utils/constants.dart';
import '../agario_game.dart';

class Pellet extends PositionComponent with HasGameRef<AgarIoGame> {
  static const List<Color> palette = [
    Color(0xFFFF4444), Color(0xFFFF8800), Color(0xFFFFDD00), Color(0xFF88FF00), Color(0xFF00FF88),
    Color(0xFF00FFFF), Color(0xFF0088FF), Color(0xFF8800FF), Color(0xFFFF00FF), Color(0xFFFF0055),
    Color(0xFFFFFFFF), Color(0xFFFF6644), Color(0xFF44FF66), Color(0xFF4466FF), Color(0xFFFFAA44),
  ];

  final Color color;
  final double massValue = 1.0;
  final double baseRadius = 5.0;
  late double _phase;
  bool isEaten = false;

  Pellet({required Vector2 position})
      : color = palette[Random().nextInt(palette.length)],
        super(
          position: position,
          size: Vector2.all(10.0),
          anchor: Anchor.center,
        ) {
    _phase = Random().nextDouble() * pi * 2;
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (isEaten) return;

    // Pulsing: sin-wave scale animation, amplitude 0.15, period 2.0s
    final time = gameRef.elapsedTime + _phase;
    final pulse = 1.0 + 0.15 * sin(time * pi * 2 / 2.0);
    scale = Vector2.all(pulse);
  }

  @override
  void render(Canvas canvas) {
    if (isEaten) return;

    final paint = Paint()..color = color;
    canvas.drawCircle(const Offset(5, 5), baseRadius, paint);

    // Shine: small white circle at top-left (radius 1.5, opacity 0.4)
    final shinePaint = Paint()..color = Colors.white.withOpacity(0.4);
    canvas.drawCircle(const Offset(3.5, 3.5), 1.5, shinePaint);
  }

  void eat() {
    if (isEaten) return;
    isEaten = true;
    
    // Eating animation: scale to 0 with opacity fade over 150ms, then remove
    add(ScaleEffect.to(Vector2.zero(), EffectController(duration: 0.15)));
    add(OpacityEffect.to(0, EffectController(duration: 0.15))..onComplete = () {
      removeFromParent();
    });
  }
}
