import '../world/game_world.dart';
import '../world/player_cell.dart';
import '../world/cell.dart';

abstract class BaseGameMode {
  String get modeName;
  bool get hasTeams;
  
  void onStart(GameWorld world);
  void update(double dt, GameWorld world);
  void onPlayerDeath(PlayerCell player, Cell killer);
  void onRespawn(PlayerCell player);
  bool isGameOver();
  Map<String, dynamic> getScoreInfo();
}
