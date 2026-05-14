import 'dart:math';
import 'package:flutter/material.dart';
import '../world/game_world.dart';
import '../world/player_cell.dart';
import '../world/cell.dart';
import '../world/bot_cell.dart';
import 'base_game_mode.dart';

enum TeamColor { red, blue, green }

class TeamsMode extends BaseGameMode {
  @override
  String get modeName => 'Teams';

  @override
  bool get hasTeams => true;

  final Map<TeamColor, double> teamScores = {
    TeamColor.red: 0,
    TeamColor.blue: 0,
    TeamColor.green: 0,
  };

  @override
  void onStart(GameWorld world) {
    _assignTeams(world);
  }

  void _assignTeams(GameWorld world) {
    final random = Random();
    // Assign player
    world.player.team = TeamColor.values[random.nextInt(3)];
    
    // Assign bots evenly
    int i = 0;
    for (var cell in world.cells) {
      if (cell is BotCell) {
        cell.team = TeamColor.values[i % 3];
        i++;
      }
    }
  }

  @override
  void update(double dt, GameWorld world) {
    // Reset scores
    teamScores[TeamColor.red] = 0;
    teamScores[TeamColor.blue] = 0;
    teamScores[TeamColor.green] = 0;

    for (var cell in world.cells) {
      if (cell.team != null) {
        teamScores[cell.team!] = (teamScores[cell.team!] ?? 0) + cell.mass;
      }
    }
    
    // Check for win condition gap > 30%
    double totalMass = teamScores.values.reduce((a, b) => a + b);
    if (totalMass > 0) {
      for (var team in TeamColor.values) {
        if (teamScores[team]! / totalMass > 0.6) { // Simplified winning condition
           // Trigger win
        }
      }
    }
  }

  @override
  void onPlayerDeath(PlayerCell player, Cell killer) {}

  @override
  void onRespawn(PlayerCell player) {
    // Keep team or assign new one? Usually keep team in session
    player.mass = 10.0;
  }

  @override
  bool isGameOver() => false;

  @override
  Map<String, dynamic> getScoreInfo() {
    return {
      'teamScores': teamScores,
      'mode': modeName,
    };
  }
}

extension TeamCell on Cell {
  static final Map<Cell, TeamColor> _teamMap = {};
  TeamColor? get team => _teamMap[this];
  set team(TeamColor? value) {
    if (value == null) _teamMap.remove(this);
    else _teamMap[this] = value;
    
    // Apply team color tint/ring logic in render if needed
    if (value != null) {
      switch (value) {
        case TeamColor.red: color = Colors.red; break;
        case TeamColor.blue: color = Colors.blue; break;
        case TeamColor.green: color = Colors.green; break;
      }
    }
  }
}
