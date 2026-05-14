import 'package:hive_flutter/hive_flutter.dart';
import '../world/game_world.dart';
import '../world/player_cell.dart';
import '../world/cell.dart';
import '../../utils/constants.dart';
import 'base_game_mode.dart';

class FFAMode extends BaseGameMode {
  @override
  String get modeName => 'FFA';

  @override
  bool get hasTeams => false;

  double _maxMass = 0;

  @override
  void onStart(GameWorld world) {
    _maxMass = 0;
  }

  @override
  void update(double dt, GameWorld world) {
    double currentTotalMass = 0;
    for (var cell in world.cells) {
      if (cell is PlayerCell) {
        currentTotalMass += cell.mass;
      }
    }
    
    if (currentTotalMass > _maxMass) {
      _maxMass = currentTotalMass;
      _saveHighScore();
    }
  }

  Future<void> _saveHighScore() async {
    final box = Hive.box('game_stats');
    double currentPB = box.get('ffa_pb', defaultValue: 0.0);
    if (_maxMass > currentPB) {
      await box.put('ffa_pb', _maxMass);
    }
  }

  @override
  void onPlayerDeath(PlayerCell player, Cell killer) {
    // In FFA, we just wait for respawn
  }

  @override
  void onRespawn(PlayerCell player) {
    player.mass = 10.0;
    final random = Random();
    // Simplified spawn logic: find a random position
    // A high-fidelity clone would look for a low-density area
    player.position.setValues(
      random.nextDouble() * MAP_SIZE,
      random.nextDouble() * MAP_SIZE,
    );
  }

  @override
  bool isGameOver() => false;

  @override
  Map<String, dynamic> getScoreInfo() {
    return {
      'maxMass': _maxMass,
      'mode': modeName,
    };
  }
}
