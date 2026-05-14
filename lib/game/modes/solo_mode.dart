import 'dart:math';
import '../world/game_world.dart';
import '../world/player_cell.dart';
import '../world/cell.dart';
import '../world/bot_cell.dart';
import 'base_game_mode.dart';

class SoloMode extends BaseGameMode {
  @override
  String get modeName => 'Solo';

  @override
  bool get hasTeams => false;

  double personalBest = 0;

  @override
  void onStart(GameWorld world) {
    // Solo mode: exactly 29 bots
    // (Actual spawning usually handled in game_world, but mode can enforce it)
  }

  @override
  void update(double dt, GameWorld world) {
    // Ensuring bot counts and types (Logic in OfflineManager usually, but we can verify here)
    
    // Track PB
    double currentMass = world.player.totalMass;
    if (currentMass > personalBest) personalBest = currentMass;
  }

  @override
  void onPlayerDeath(PlayerCell player, Cell killer) {
    onRespawn(player);
  }

  @override
  void onRespawn(PlayerCell player) {
    player.mass = 20.0;
  }

  @override
  bool isGameOver() => false;

  @override
  Map<String, dynamic> getScoreInfo() {
    return {
      'pb': personalBest,
      'mode': modeName,
    };
  }
}
