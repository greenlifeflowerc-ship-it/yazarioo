import 'dart:math';
import 'package:flame/components.dart';
import '../agario_game.dart';
import '../world/bot_cell.dart';
import '../world/pellet.dart';
import '../world/player_cell.dart';
import '../../utils/constants.dart';

class BotAISystem {
  final Random _random = Random();
  int _botUpdateIndex = 0;

  void update(double dt, AgarIoGame game) {
    final bots = game.gameWorld.children.whereType<BotCell>().toList();
    if (bots.isEmpty) return;

    // Performance: Staggered updates - rotate through 1/3 of bots each frame
    int botsPerFrame = (bots.length / 3).ceil();
    
    for (int i = 0; i < botsPerFrame; i++) {
      _botUpdateIndex = (_botUpdateIndex + 1) % bots.length;
      final bot = bots[_botUpdateIndex];
      _updateSingleBot(bot, game);
    }
  }

  void _updateSingleBot(BotCell bot, AgarIoGame game) {
    final pellets = game.gameWorld.pellets;
    final players = game.gameWorld.children.whereType<PlayerCell>();
    final otherBots = game.gameWorld.children.whereType<BotCell>();

    // 1. Avoid larger cells (Flee)
    Cell? threat;
    double minThreatDist = 400;

    for (final other in [...players, ...otherBots]) {
      if (other == bot || other.splitGroup == bot.splitGroup) continue;
      double dist = bot.position.distanceTo(other.position);
      if (other.mass > bot.mass * 1.1 && dist < minThreatDist) {
        minThreatDist = dist;
        threat = other;
      }
    }

    if (threat != null) {
      Vector2 runDir = (bot.position - threat.position).normalized();
      bot.targetPosition = bot.position + runDir * 300;
      return;
    }

    // 2. Chase smaller cells
    Cell? prey;
    double minPreyDist = 600;

    for (final other in [...players, ...otherBots]) {
      if (other == bot || other.splitGroup == bot.splitGroup) continue;
      double dist = bot.position.distanceTo(other.position);
      if (bot.mass > other.mass * 1.1 && dist < minPreyDist) {
        minPreyDist = dist;
        prey = other;
      }
    }

    if (prey != null) {
      bot.targetPosition = prey.position.clone();
      return;
    }

    // 3. Forage for pellets
    Pellet? nearestPellet;
    double minPelletDist = 1000;

    for (final pellet in pellets) {
      if (pellet.isEaten) continue;
      double dist = bot.position.distanceTo(pellet.position);
      if (dist < minPelletDist) {
        minPelletDist = dist;
        nearestPellet = pellet;
      }
    }

    if (nearestPellet != null) {
      bot.targetPosition = nearestPellet.position;
    } else if (bot.targetPosition == null || bot.position.distanceTo(bot.targetPosition!) < 50) {
      bot.targetPosition = Vector2(
        _random.nextDouble() * MAP_SIZE,
        _random.nextDouble() * MAP_SIZE,
      );
    }
  }
}
