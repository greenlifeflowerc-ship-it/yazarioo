import 'dart:math';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../../utils/constants.dart';
import '../agario_game.dart';
import '../world/bot_cell.dart';
import '../world/game_world.dart';
import '../world/cell.dart';
import 'base_game_mode.dart';
import 'teams_mode.dart';

class OfflineManager extends Component with HasGameRef<AgarIoGame> {
  final Random _random = Random();
  final List<String> _botNames = [
    'Baiter', 'Splitter', 'Wojak', 'Doge', 'Rex', 'Sirius', 'Nova', 'Blob',
    'Yolo', 'Gamer', 'Pro', 'Noob', 'Alpha', 'Omega', 'Zen', 'Void',
    'Spark', 'Shadow', 'Ghost', 'Titan', 'Atlas', 'Orbit', 'Pulse', 'Aura',
    'Vortex', 'Quake', 'Static', 'Lunar', 'Solar', 'Echo'
  ];

  final Map<int, double> _respawnTimers = {};

  @override
  void update(double dt) {
    super.update(dt);
    _handleRespawns(dt);
    _maintainBotCount();
  }

  void _handleRespawns(double dt) {
    final keys = _respawnTimers.keys.toList();
    for (final id in keys) {
      _respawnTimers[id] = _respawnTimers[id]! - dt;
      if (_respawnTimers[id]! <= 0) {
        _spawnNewBot();
        _respawnTimers.remove(id);
      }
    }
  }

  void _maintainBotCount() {
    final world = gameRef.gameWorld;
    final Set<int> activeGroups = {};
    for (final cell in world.cells) {
      if (cell is BotCell) {
        activeGroups.add(cell.splitGroup);
      }
    }

    int currentBots = activeGroups.length + _respawnTimers.length;
    if (currentBots < BOT_COUNT_OFFLINE) {
      // If we are below count and not already waiting for a respawn for that slot
      _spawnNewBot();
    }
  }

  void notifyBotDeath(int groupId) {
    _respawnTimers[groupId] = 5.0; // 5 second respawn delay
  }

  void _spawnNewBot() {
    final world = gameRef.gameWorld;
    final randomPos = _findLowDensitySpawn();
    final name = _botNames[_random.nextInt(_botNames.length)];
    final color = Colors.primaries[_random.nextInt(Colors.primaries.length)];
    final groupId = _random.nextInt(1000000);

    final bot = BotCell(
      position: randomPos,
      mass: 20.0,
      color: color,
      name: name,
      splitGroup: groupId,
      botGroup: [],
    );

    // Mode specific initialization
    if (world.currentMode is TeamsMode) {
      final teamsMode = world.currentMode as TeamsMode;
      // Assign to team with lowest mass or random
      (bot as Cell).team = TeamColor.values[_random.nextInt(3)];
    }

    world.addCell(bot);
  }

  Vector2 _findLowDensitySpawn() {
    // Spatial-hash aware spawn
    // For now, random within map, but avoiding very center
    return Vector2(
      500 + _random.nextDouble() * (MAP_SIZE - 1000),
      500 + _random.nextDouble() * (MAP_SIZE - 1000),
    );
  }

  void onStart() {
    for (int i = 0; i < BOT_COUNT_OFFLINE; i++) {
      _spawnNewBot();
    }
  }
}
