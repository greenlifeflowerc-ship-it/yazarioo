import 'dart:math';
import 'package:flame/components.dart';
import '../world/game_world.dart';
import '../world/player_cell.dart';
import '../world/cell.dart';
import '../world/ejected_mass.dart';
import '../../utils/constants.dart';
import 'base_game_mode.dart';

class RushMode extends BaseGameMode {
  @override
  String get modeName => 'Rush';

  @override
  bool get hasTeams => false;

  double burstCooldown = 0;
  double timeLeft = 300; // 5 minutes in seconds

  @override
  void onStart(GameWorld world) {
    timeLeft = 300;
  }

  @override
  void update(double dt, GameWorld world) {
    if (burstCooldown > 0) {
      burstCooldown -= dt;
    }
    
    if (timeLeft > 0) {
      timeLeft -= dt;
    }
  }

  /// Perform a BURST instead of a standard eject
  void performBurst(PlayerCell player, Vector2 direction) {
    if (burstCooldown > 0) return;
    
    bool ejectedAny = false;
    for (final cell in player.myCells) {
      if (cell.mass <= 30) continue; // Slightly higher min for burst

      // Lose 5 blobs * 16 mass = 80 total loss? 
      // Or maybe 5 blobs of 5 mass each? Prompt says "ejects 5 mass blobs at once"
      // Let's say it ejects 5 blobs of 12 mass each (standard EJECT_MASS).
      // Total loss per cell: 5 * EJECT_LOSS (16) = 80.
      if (cell.mass < 100) continue; 

      cell.mass -= 80;
      ejectedAny = true;

      // Eject 5 blobs in a spread pattern
      for (int i = -2; i <= 2; i++) {
        double angleOffset = i * 0.2; // ~11 degrees spread
        Vector2 burstDir = direction.clone()..rotate(angleOffset);
        
        final ejected = EjectedMass(
          position: cell.position + burstDir * (cell.radius + 20),
          color: cell.color,
          velocity: burstDir * EJECT_LAUNCH_SPEED,
          ownerId: cell.splitGroup,
        );
        player.gameRef.gameWorld.add(ejected);
        player.gameRef.gameWorld.ejectedMasses.add(ejected);
      }
    }

    if (ejectedAny) {
      burstCooldown = 2.0;
      // Play sound
    }
  }

  @override
  void onPlayerDeath(PlayerCell player, Cell killer) {}

  @override
  void onRespawn(PlayerCell player) {
    player.mass = 20.0;
  }

  @override
  bool isGameOver() => timeLeft <= 0;

  @override
  Map<String, dynamic> getScoreInfo() {
    return {
      'cooldown': burstCooldown,
      'timeLeft': timeLeft,
      'mode': modeName,
    };
  }
}
