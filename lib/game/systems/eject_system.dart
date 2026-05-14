import 'package:flame/components.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/material.dart';
import '../world/player_cell.dart';
import '../world/ejected_mass.dart';
import '../../utils/constants.dart';

class EjectSystem {
  void performEject(PlayerCell player, Vector2 direction) {
    bool ejectedAny = false;

    for (final cell in player.myCells) {
      // 1. Minimum mass to eject: 26 units
      if (cell.mass <= EJECT_MASS_MIN) continue;

      // 2. Reduce cell mass by EJECT_LOSS (16.0)
      cell.mass -= EJECT_LOSS;
      ejectedAny = true;

      // 3. Create EjectedMass
      // position = cell.position + direction * (cell.radius + 20)
      final spawnPos = cell.position + (direction * (cell.radius + 20));
      
      // color = cell.color (slightly lightened by 20%)
      final hslColor = HSLColor.fromColor(cell.color);
      final lightenedColor = hslColor.withLightness((hslColor.lightness + 0.2).clamp(0.0, 1.0)).toColor();

      final ejected = EjectedMass(
        position: spawnPos,
        color: lightenedColor,
        velocity: direction * EJECT_LAUNCH_SPEED,
        ownerId: cell.splitGroup,
      );

      // Add to world
      player.gameRef.gameWorld.add(ejected);
      player.gameRef.gameWorld.ejectedMasses.add(ejected);
    }

    if (ejectedAny) {
      // 4. Play eject sound
      FlameAudio.play('sounds/eject.mp3', volume: 0.3);
    }
  }
}
