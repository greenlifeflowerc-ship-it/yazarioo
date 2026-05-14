import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../game/services/progression_service.dart';

class DailyRewardScreen extends StatelessWidget {
  const DailyRewardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A1A),
      appBar: AppBar(
        title: const Text("DAILY REWARDS", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Consumer<ProgressionService>(
        builder: (context, service, child) {
          final player = service.player;
          final canClaim = service.canClaimDaily();
          final streak = player.loginStreak;

          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                const Text(
                  "Log in daily to earn DNA and exclusive skins!",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
                const SizedBox(height: 40),
                Expanded(
                  child: GridView.builder(
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.8,
                    ),
                    itemCount: 7,
                    itemBuilder: (context, index) {
                      final day = index + 1;
                      final isClaimed = day <= streak;
                      final isToday = day == streak + 1 && canClaim;
                      final isLocked = day > streak + (canClaim ? 1 : 0);

                      return _RewardCard(
                        day: day,
                        isClaimed: isClaimed,
                        isToday: isToday,
                        isLocked: isLocked,
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 60,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: canClaim ? Colors.blueAccent : Colors.white10,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: canClaim ? () => service.claimDailyReward() : null,
                    child: Text(
                      canClaim ? "CLAIM TODAY'S REWARD" : "COME BACK TOMORROW",
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                  ),
                ).animate(target: canClaim ? 1 : 0).shimmer(duration: 2.seconds),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _RewardCard extends StatelessWidget {
  final int day;
  final bool isClaimed;
  final bool isToday;
  final bool isLocked;

  const _RewardCard({
    required this.day,
    required this.isClaimed,
    required this.isToday,
    required this.isLocked,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isToday ? Colors.blueAccent.withOpacity(0.2) : Colors.white10,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isToday ? Colors.blueAccent : (isClaimed ? Colors.greenAccent : Colors.white10),
          width: 2,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text("DAY $day", style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Icon(
            day == 7 ? Icons.card_giftcard : Icons.dna,
            color: isLocked ? Colors.white24 : (day == 7 ? Colors.orange : Colors.blueAccent),
            size: 32,
          ),
          const SizedBox(height: 8),
          Text(
            day == 7 ? "SPECIAL" : "${day * 20} DNA",
            style: TextStyle(
              fontSize: 10,
              color: isLocked ? Colors.white24 : Colors.white,
            ),
          ),
          if (isClaimed)
            const Padding(
              padding: EdgeInsets.only(top: 4),
              child: Icon(Icons.check_circle, color: Colors.greenAccent, size: 16),
            ),
        ],
      ),
    );
  }
}
