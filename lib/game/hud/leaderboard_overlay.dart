import 'dart:async';
import 'package:flutter/material.dart';
import '../agario_game.dart';

class LeaderboardOverlay extends StatefulWidget {
  final AgarIoGame game;

  const LeaderboardOverlay({super.key, required this.game});

  @override
  State<LeaderboardOverlay> createState() => _LeaderboardOverlayState();
}

class _LeaderboardOverlayState extends State<LeaderboardOverlay> {
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scores = widget.game.leaderboardData;
    if (scores.isEmpty) return const SizedBox.shrink();

    final localPlayerName = widget.game.localPlayer.name;
    final top10 = scores.take(10).toList();
    final maxMass = top10.isNotEmpty ? top10.first.value : 1.0;
    
    int playerRank = scores.indexWhere((e) => e.key == localPlayerName) + 1;
    bool isPlayerInTop10 = playerRank > 0 && playerRank <= 10;

    return Align(
      alignment: Alignment.topRight,
      child: Container(
        margin: const EdgeInsets.all(8),
        width: 180,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.5),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(
              child: Text(
                'Leaderboard',
                style: TextStyle(
                  color: Colors.white, 
                  fontSize: 12, 
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 6),
            ...top10.asMap().entries.map((entry) {
              final index = entry.key;
              final score = entry.value;
              final isLocal = score.key == localPlayerName;
              
              // Find color for dot (ideally cached in game state, but we search here)
              Color cellColor = Colors.grey;
              try {
                cellColor = widget.game.gameWorld.cells.firstWhere((c) => c.name == score.key).color;
              } catch (_) {}

              return _LeaderboardRow(
                rank: index + 1,
                name: score.key,
                mass: score.value,
                maxMass: maxMass,
                isLocal: isLocal,
                color: cellColor,
              );
            }),
            if (!isPlayerInTop10 && playerRank > 0) ...[
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 4),
                child: Divider(color: Colors.white24, height: 1),
              ),
              _LeaderboardRow(
                rank: playerRank,
                name: localPlayerName,
                mass: widget.game.localPlayer.myCells.fold(0.0, (s, c) => s + c.mass),
                maxMass: maxMass,
                isLocal: true,
                color: widget.game.localPlayer.color,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LeaderboardRow extends StatelessWidget {
  final int rank;
  final String name;
  final double mass;
  final double maxMass;
  final bool isLocal;
  final Color color;

  const _LeaderboardRow({
    required this.rank,
    required this.name,
    required this.mass,
    required this.maxMass,
    required this.isLocal,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    String displayName = name.length > 12 ? '${name.substring(0, 11)}…' : name;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(vertical: 1, horizontal: 4),
      margin: const EdgeInsets.symmetric(vertical: 1),
      decoration: BoxDecoration(
        color: isLocal ? Colors.white.withOpacity(0.2) : Colors.transparent,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 18,
                child: Text(
                  '$rank.',
                  style: TextStyle(
                    color: Colors.white70, 
                    fontSize: 10, 
                    fontWeight: rank == 1 ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  displayName,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: rank == 1 ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
              Text(
                mass.toInt().toString(),
                style: const TextStyle(color: Colors.white70, fontSize: 9),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Container(
            height: 2,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white10,
              borderRadius: BorderRadius.circular(1),
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                height: 2,
                width: 160 * (mass / maxMass).clamp(0.01, 1.0),
                decoration: BoxDecoration(
                  color: isLocal ? Colors.blueAccent : Colors.white54,
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
