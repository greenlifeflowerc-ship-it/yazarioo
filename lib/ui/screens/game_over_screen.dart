import 'package:flutter/material.dart';

class GameOverOverlay extends StatelessWidget {
  final String killerName;
  final Color killerColor;
  final int maxMass;
  final String timeSurvived;
  final int xpGained;
  final VoidCallback onRespawn;
  final VoidCallback onMainMenu;

  const GameOverOverlay({
    super.key,
    required this.killerName,
    required this.killerColor,
    required this.maxMass,
    required this.timeSurvived,
    required this.xpGained,
    required this.onRespawn,
    required this.onMainMenu,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withOpacity(0.7),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'GAME OVER',
              style: TextStyle(
                color: Colors.white,
                fontSize: 48,
                fontWeight: FontWeight.bold,
                letterSpacing: 4,
              ),
            ),
            const SizedBox(height: 20),
            RichText(
              text: TextSpan(
                text: 'You were eaten by ',
                style: const TextStyle(color: Colors.white, fontSize: 20),
                children: [
                  TextSpan(
                    text: killerName,
                    style: TextStyle(
                      color: killerColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 22,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            _buildStatRow('Max Mass', maxMass.toString()),
            _buildStatRow('Time Survived', timeSurvived),
            _buildStatRow('XP Gained', '+$xpGained'),
            const SizedBox(height: 50),
            ElevatedButton(
              onPressed: onRespawn,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
              child: const Text(
                'RESPAWN',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
            const SizedBox(height: 15),
            OutlinedButton(
              onPressed: onMainMenu,
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.white, width: 2),
                padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
              child: const Text(
                'MAIN MENU',
                style: TextStyle(fontSize: 18, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('$label: ', style: const TextStyle(color: Colors.grey, fontSize: 18)),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
