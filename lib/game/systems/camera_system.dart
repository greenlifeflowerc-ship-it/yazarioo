import 'dart:math';
import 'dart:ui';
import 'package:flame/components.dart';
import '../world/player_cell.dart';
import '../../utils/constants.dart';

class CameraSystem {
  Vector2 targetPosition = Vector2.zero();
  double targetZoom = 1.0;
  double currentZoom = 1.0;
  Vector2 currentPosition = Vector2.zero();

  bool _initialized = false;
  bool _isDead = false;
  double _deathTimer = 0;
  Vector2 _deathSpot = Vector2.zero();

  void update(double dt, PlayerCell player, CameraComponent camera) {
    // Initialize position on first update to avoid jumping from (0,0)
    if (!_initialized && player.myCells.isNotEmpty) {
      currentPosition = player.position.clone();
      targetPosition = player.position.clone();
      _initialized = true;
    }

    // Check for player death (no pieces left)
    if (player.myCells.isEmpty && !_isDead) {
      _isDead = true;
      _deathTimer = 0;
      _deathSpot = currentPosition.clone();
    }

    if (_isDead) {
      _deathTimer += dt;
      targetZoom = 0.4;
      targetPosition = _deathSpot;

      if (_deathTimer >= 2.0) {
        player.gameRef.overlays.add('GameOver');
      }
    } else if (player.myCells.isNotEmpty) {
      // 1. Calculate center of mass and bounding box
      double totalMass = 0;
      Vector2 weightedPosSum = Vector2.zero();

      double minX = double.infinity;
      double maxX = double.negativeInfinity;
      double minY = double.infinity;
      double maxY = double.negativeInfinity;

      for (final cell in player.myCells) {
        totalMass += cell.mass;
        weightedPosSum += cell.position * cell.mass;

        final r = cell.radius;
        minX = min(minX, cell.position.x - r);
        maxX = max(maxX, cell.position.x + r);
        minY = min(minY, cell.position.y - r);
        maxY = max(maxY, cell.position.y + r);
      }

      if (totalMass > 0) {
        targetPosition = weightedPosSum / totalMass;

        // 2. Calculate target zoom based on mass
        targetZoom = (1.0 / sqrt(totalMass / 100)).clamp(0.08, 1.2);

        // Factor in the bounding box size if split
        if (player.myCells.length > 1) {
          double bbWidth = maxX - minX;
          double bbHeight = maxY - minY;
          double screenWidth = player.gameRef.size.x;

          if (screenWidth > 0) {
            double spreadFactor = max(bbWidth, bbHeight) / screenWidth;
            targetZoom = min(targetZoom, 1.0 / (spreadFactor * 1.5));
            targetZoom = targetZoom.clamp(0.08, 1.2);
          }
        }
      }
    }

    // 3. Smooth interpolation
    currentZoom = lerpDouble(currentZoom, targetZoom, 0.05) ?? currentZoom;
    currentPosition = Vector2(
      lerpDouble(currentPosition.x, targetPosition.x, 0.08) ?? currentPosition.x,
      lerpDouble(currentPosition.y, targetPosition.y, 0.08) ?? currentPosition.y,
    );

    // 4. Apply to Flame camera
    camera.viewfinder.zoom = currentZoom;
    camera.viewfinder.position = currentPosition;
  }
}
