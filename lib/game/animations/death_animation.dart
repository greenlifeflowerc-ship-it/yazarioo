import 'package:flame/components.dart';
import 'package:flame/effects.dart';
import 'package:flutter/material.dart';
import '../world/player_cell.dart';

class DeathAnimation {
  static void play(PlayerCell player, Function onComplete) {
    // 1. Cell shrinks
    player.add(ScaleEffect.to(
      Vector2.all(0.0),
      EffectController(duration: 0.5, curve: Curves.easeIn),
    ));

    // 2. Camera zoom out handled by CameraSystem (it detects empty myCells)
    
    // 3. White flash overlay
    final flash = RectangleComponent(
      size: player.gameRef.size,
      paint: Paint()..color = Colors.white.withOpacity(0.0),
      priority: 1000,
    );
    player.gameRef.add(flash);

    flash.add(SequenceEffect([
      OpacityEffect.to(0.4, EffectController(duration: 0.3)),
      OpacityEffect.to(0.0, EffectController(duration: 0.3)),
    ], onComplete: () => flash.removeFromParent()));

    // 4. Delay and show GameOver
    Future.delayed(const Duration(milliseconds: 1500), () {
      onComplete();
    });
  }
}
