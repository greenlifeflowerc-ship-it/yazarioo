import 'package:flame/components.dart';
import '../agario_game.dart';
import '../world/player_cell.dart';
import '../../utils/constants.dart';

class MovementSystem {
  void update(double dt, AgarIoGame game) {
    final player = game.gameWorld.player;
    final List<PlayerCell> myCells = player.myCells;

    if (myCells.isEmpty) return;

    // Calculate Center of Mass
    Vector2 centerOfMass = Vector2.zero();
    double totalMass = 0;
    for (final cell in myCells) {
      centerOfMass += cell.position * cell.mass;
      totalMass += cell.mass;
    }
    if (totalMass > 0) {
      centerOfMass /= totalMass;
    }

    final joystickDir = game.joystickDirection;
    final speedMultiplier = game.joystickSpeedMultiplier;

    for (final cell in myCells) {
      // 1. Compute target velocity
      // Note: Direction is from the joystick, not cursor position
      Vector2 targetVelocity = Vector2.zero();
      if (joystickDir.length > 0) {
        targetVelocity = joystickDir * cell.speed * speedMultiplier;
      }

      // 2. Smoothly interpolate velocity (lerp factor 0.15 per frame-ish)
      // Since update is called with dt, we adjust the factor
      double lerpFactor = 1 - (1 - 0.15); // This is a simplification
      cell.velocity.lerp(targetVelocity, 10 * dt); 

      // 3. Apply Attraction Force toward Center of Mass if split
      if (myCells.length > 1 && cell.mergeTimer > 0) {
        Vector2 toCenter = centerOfMass - cell.position;
        double dist = toCenter.length;
        if (dist > 0) {
          // Force = 0.001 * distance
          cell.position.add(toCenter.normalized() * (0.001 * dist * cell.speed));
        }
      }

      // 4. Position update is handled by Cell.update using cell.velocity
      // But we can override or ensure it happens here if preferred.
      // Cell.update currently does: position += velocity * dt;
    }
  }
}
