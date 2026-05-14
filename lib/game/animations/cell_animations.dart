import 'dart:math';
import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';
import '../world/cell.dart';

class CellAnimations {
  static void playEatAnimation(Cell eater, Cell eaten, Function onComplete) {
    // 1. Eaten cell shrinks and fades
    eaten.add(ScaleEffect.to(
      Vector2.all(0.0),
      EffectController(duration: 0.2, curve: Curves.easeIn),
      onComplete: onComplete,
    ));
    eaten.add(OpacityEffect.to(
      0.0,
      EffectController(duration: 0.2),
    ));

    // 2. Eater white ring flash
    final ring = CircleComponent(
      radius: eater.radius,
      anchor: Anchor.center,
      position: eater.size / 2,
      paint: Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.0,
    );
    eater.add(ring);
    
    ring.add(ScaleEffect.by(
      Vector2.all(1.2),
      EffectController(duration: 0.3),
    ));
    ring.add(OpacityEffect.to(
      0.0,
      EffectController(duration: 0.3),
      onComplete: () => ring.removeFromParent(),
    ));

    // 3. Floating text
    playMassFloatText(eaten.position, eaten.mass.toInt());
  }

  static void playSplitAnimation(Cell newCell) {
    newCell.scale = Vector2.all(1.3);
    newCell.opacity = 0.5;

    newCell.add(ScaleEffect.to(
      Vector2.all(1.0),
      EffectController(duration: 0.4, curve: Curves.elasticOut),
    ));
    newCell.add(OpacityEffect.to(
      1.0,
      EffectController(duration: 0.2),
    ));
  }

  static void playMergeAnimation(Cell absorber, Cell absorbed, Function onComplete) {
    // Absorber pulse
    absorber.add(SequenceEffect([
      ScaleEffect.to(Vector2.all(1.15), EffectController(duration: 0.25, curve: Curves.easeOut)),
      ScaleEffect.to(Vector2.all(1.0), EffectController(duration: 0.25, curve: Curves.easeIn)),
    ]));

    // Absorbed shrink
    absorbed.add(ScaleEffect.to(
      Vector2.all(0.0),
      EffectController(duration: 0.3, curve: Curves.easeIn),
      onComplete: onComplete,
    ));
  }

  static void playMassFloatText(Vector2 position, int mass) {
    final text = TextComponent(
      text: '+$mass',
      position: position.clone(),
      anchor: Anchor.center,
      textRenderer: TextPaint(
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );

    // Get the game world or game reference - usually by adding to world
    // For this example, we assume it's added to the game world via a static ref or provided later
    // For now, let's assume we need to return it or add it to a global particle system
  }

  static void playGrowRingEffect(Cell cell) {
    final ring = CircleComponent(
      radius: cell.radius,
      anchor: Anchor.center,
      position: cell.size / 2,
      paint: Paint()
        ..color = Colors.white.withOpacity(0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
    cell.add(ring);
    
    ring.add(ScaleEffect.to(
      Vector2.all(1.2),
      EffectController(duration: 0.4),
    ));
    ring.add(OpacityEffect.to(
      0.0,
      EffectController(duration: 0.4),
      onComplete: () => ring.removeFromParent(),
    ));
  }
}
