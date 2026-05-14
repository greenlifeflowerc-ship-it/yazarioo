import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../game/services/progression_service.dart';
import '../../data/models/player_model.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A1A),
      appBar: AppBar(
        title: const Text("PLAYER PROFILE", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Consumer<ProgressionService>(
        builder: (context, service, child) {
          final player = service.player;
          
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                _buildAvatar(player),
                const SizedBox(height: 16),
                Text(player.name, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
                _buildLevelBadge(player),
                const SizedBox(height: 32),
                
                _buildXPBar(player),
                const SizedBox(height: 32),
                
                _buildLeagueInfo(player),
                const SizedBox(height: 32),
                
                _buildStatsGrid(player),
                const SizedBox(height: 32),
                
                _buildCurrencyRow(player),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAvatar(PlayerModel player) {
    return Container(
      width: 150,
      height: 150,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.blueAccent.withOpacity(0.2),
        border: Border.all(color: Colors.blueAccent, width: 4),
        boxShadow: [
          BoxShadow(color: Colors.blueAccent.withOpacity(0.3), blurRadius: 20, spreadRadius: 5),
        ],
      ),
      child: Center(
        child: Text(
          player.name[0].toUpperCase(),
          style: const TextStyle(fontSize: 64, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildLevelBadge(PlayerModel player) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.orange,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        "LEVEL ${player.level}",
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
      ),
    );
  }

  Widget _buildXPBar(PlayerModel player) {
    final progress = player.xp / player.xpToNextLevel;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text("EXPERIENCE", style: TextStyle(color: Colors.white54, fontSize: 12, fontWeight: FontWeight.bold)),
            Text("${player.xp.toInt()} / ${player.xpToNextLevel.toInt()} XP", style: const TextStyle(color: Colors.white54, fontSize: 12)),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 12,
            backgroundColor: Colors.white10,
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.blueAccent),
          ),
        ),
      ],
    );
  }

  Widget _buildLeagueInfo(PlayerModel player) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          _getLeagueIcon(player.currentLeague),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(player.currentLeague.toUpperCase(), 
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 2)),
                Text("${player.leaguePoints} League Points", style: const TextStyle(color: Colors.white54)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _getLeagueIcon(String league) {
    Color color;
    switch (league) {
      case 'Bronze': color = Colors.brown; break;
      case 'Silver': color = Colors.grey; break;
      case 'Gold': color = Colors.amber; break;
      case 'Diamond': color = Colors.cyanAccent; break;
      case 'Master': color = Colors.purpleAccent; break;
      default: color = Colors.white;
    }
    return Icon(Icons.shield, size: 48, color: color);
  }

  Widget _buildStatsGrid(PlayerModel player) {
    final stats = player.stats;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("CAREER STATS", style: TextStyle(color: Colors.white54, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: 2.5,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          children: [
            _buildStatCard("Total Mass Eaten", stats['totalMassEaten']?.toString() ?? '0'),
            _buildStatCard("Games Played", stats['gamesPlayed']?.toString() ?? '0'),
            _buildStatCard("Best Mass", stats['maxMass']?.toString() ?? '0'),
            _buildStatCard("Times Eaten", stats['timesEaten']?.toString() ?? '0'),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(label, style: const TextStyle(color: Colors.white38, fontSize: 10)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildCurrencyRow(PlayerModel player) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildCurrencyItem(Icons.dna, player.dna.toString(), Colors.blueAccent),
        _buildCurrencyItem(Icons.monetization_on, player.coins.toString(), Colors.amber),
      ],
    );
  }

  Widget _buildCurrencyItem(IconData icon, String value, Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(width: 8),
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
