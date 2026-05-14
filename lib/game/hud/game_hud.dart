import 'package:flutter/material.dart';
import '../agario_game.dart';
import '../modes/teams_mode.dart';
import '../modes/battle_royale_mode.dart';
import 'leaderboard_overlay.dart';
import 'minimap_overlay.dart';

class GameHUD extends StatelessWidget {
  final AgarIoGame game;

  const GameHUD({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    // Calculate total mass for the bottom display
    final double totalMass = game.localPlayer.myCells.fold(0.0, (sum, cell) => sum + cell.mass);

    return IgnorePointer(
      child: Stack(
        children: [
          // 1. Leaderboard (Top Right)
          LeaderboardOverlay(game: game),

          // 2. Minimap (Bottom Right)
          MinimapOverlay(game: game),

          // 3. Player Mass Display (Bottom Center)
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 40.0),
              child: Text(
                'Mass: ${totalMass.toInt().toLocaleString()}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  shadows: [Shadow(blurRadius: 4, color: Colors.black)],
                ),
              ),
            ),
          ),

          // 4. Mode-Specific Overlays (Top Center)
          Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.only(top: 20.0),
              child: _buildModeSpecificHUD(),
            ),
          ),

          // 5. Experience Bar (Bottom)
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              height: 4,
              width: double.infinity,
              color: Colors.white10,
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: 0.35, // Placeholder for actual XP progress
                child: Container(color: Colors.yellow.withOpacity(0.8)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeSpecificHUD() {
    final mode = game.gameWorld.currentMode;

    if (mode is TeamsMode) {
      return _buildTeamBars(mode);
    } else if (mode is BattleRoyaleMode) {
      final info = mode.getScoreInfo();
      final timer = info['timer'] as double;
      final remaining = info['playersRemaining'] as int;
      
      return Column(
        children: [
          Text(
            _formatTimer(timer),
            style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
          ),
          Text(
            '👥 $remaining alive',
            style: const TextStyle(color: Colors.white70, fontSize: 16),
          ),
        ],
      );
    }
    
    return const SizedBox.shrink();
  }

  Widget _buildTeamBars(TeamsMode mode) {
    final scores = mode.teamScores;
    final total = scores.values.fold(0.0, (a, b) => a + b);
    if (total == 0) return const SizedBox.shrink();

    return Container(
      width: 300,
      height: 20,
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(10),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Row(
          children: [
            _teamSegment(Colors.red, scores[TeamColor.red]! / total),
            _teamSegment(Colors.blue, scores[TeamColor.blue]! / total),
            _teamSegment(Colors.green, scores[TeamColor.green]! / total),
          ],
        ),
      ),
    );
  }

  Widget _teamSegment(Color color, double factor) {
    if (factor <= 0) return const SizedBox.shrink();
    return Expanded(
      flex: (factor * 1000).toInt(),
      child: Container(color: color.withOpacity(0.8)),
    );
  }

  String _formatTimer(double seconds) {
    int mins = (seconds / 60).floor();
    int secs = (seconds % 60).floor();
    return '$mins:${secs.toString().padLeft(2, '0')}';
  }
}

extension on num {
  String toLocaleString() {
    return toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},');
  }
}
