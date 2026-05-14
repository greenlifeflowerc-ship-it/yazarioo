import 'dart:math';
import 'package:flame/components.dart';
import '../world/game_world.dart';
import '../world/player_cell.dart';
import '../world/cell.dart';
import '../../utils/constants.dart';
import 'base_game_mode.dart';

class BattleRoyaleMode extends BaseGameMode {
  @override
  String get modeName => 'Battle Royale';

  @override
  bool get hasTeams => false;

  double matchTimer = 300.0; // 5 minutes
  double shrinkTimer = 30.0;
  double currentMapLimit = MAP_SIZE;
  int playersRemaining = 50;
  bool matchStarted = false;

  @override
  void onStart(GameWorld world) {
    currentMapLimit = MAP_SIZE;
    matchTimer = 300.0;
    shrinkTimer = 30.0;
    matchStarted = true;
    
    // Set initial mass to 200
    for (var cell in world.cells) {
      cell.mass = 200.0;
    }
  }

  @override
  void update(double dt, GameWorld world) {
    if (!matchStarted) return;

    matchTimer -= dt;
    shrinkTimer -= dt;

    // Arena shrinks: every 30 seconds border shrinks 5%
    if (shrinkTimer <= 0) {
      currentMapLimit *= 0.95;
      shrinkTimer = 30.0;
    }

    // Danger zone logic
    for (var cell in world.cells) {
      if (cell.position.x < (MAP_SIZE - currentMapLimit) / 2 ||
          cell.position.x > MAP_SIZE - (MAP_SIZE - currentMapLimit) / 2 ||
          cell.position.y < (MAP_SIZE - currentMapLimit) / 2 ||
          cell.position.y > MAP_SIZE - (MAP_SIZE - currentMapLimit) / 2) {
        
        // Cells LOSE 2% mass per second
        cell.mass -= cell.mass * 0.02 * dt;
        if (cell.mass < 10) {
           // Handle death by zone if necessary
        }
      }
    }

    playersRemaining = world.cells.where((c) => !c.isRemoved).length;
  }

  @override
  void onPlayerDeath(PlayerCell player, Cell killer) {
    // No respawn in Battle Royale
    matchStarted = false; // Player is out
  }

  @override
  void onRespawn(PlayerCell player) {
    // Should not be called in BR
  }

  @override
  bool isGameOver() => playersRemaining <= 1 || matchTimer <= 0;

  @override
  Map<String, dynamic> getScoreInfo() {
    return {
      'timer': matchTimer,
      'playersRemaining': playersRemaining,
      'mapLimit': currentMapLimit,
    };
  }
}
