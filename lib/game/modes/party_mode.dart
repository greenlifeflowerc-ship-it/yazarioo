import 'dart:math';
import '../world/game_world.dart';
import '../world/player_cell.dart';
import '../world/cell.dart';
import 'base_game_mode.dart';
import 'ffa_mode.dart';

class PartyMode extends BaseGameMode {
  @override
  String get modeName => 'Party';

  @override
  bool get hasTeams => subMode.hasTeams;

  final String roomCode;
  BaseGameMode subMode;
  int maxPlayers = 20;
  int botCount = 10;
  double mapScale = 1.0;
  bool isStarted = false;
  double startCountdown = 0;

  PartyMode({
    required this.roomCode,
    BaseGameMode? initialSubMode,
  }) : subMode = initialSubMode ?? FFAMode();

  void configure({BaseGameMode? mode, int? bots, double? scale}) {
    if (mode != null) subMode = mode;
    if (bots != null) botCount = bots;
    if (scale != null) mapScale = scale;
  }

  void startParty() {
    startCountdown = 5.0; // 5 second countdown
  }

  @override
  void onStart(GameWorld world) {
    subMode.onStart(world);
  }

  @override
  void update(double dt, GameWorld world) {
    if (startCountdown > 0) {
      startCountdown -= dt;
      if (startCountdown <= 0) {
        isStarted = true;
      }
    }

    if (isStarted) {
      subMode.update(dt, world);
    }
  }

  @override
  void onPlayerDeath(PlayerCell player, Cell killer) {
    subMode.onPlayerDeath(player, killer);
  }

  @override
  void onRespawn(PlayerCell player) {
    subMode.onRespawn(player);
  }

  @override
  bool isGameOver() => subMode.isGameOver();

  @override
  Map<String, dynamic> getScoreInfo() {
    final info = subMode.getScoreInfo();
    info['roomCode'] = roomCode;
    info['isStarted'] = isStarted;
    info['countdown'] = startCountdown;
    return info;
  }
}
