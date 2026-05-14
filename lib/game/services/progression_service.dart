import 'dart:math';
import 'package:flutter/material.dart';
import '../../data/models/player_model.dart';
import '../../data/repositories/profile_repo.dart';
import '../audio/audio_manager.dart';

class ProgressionService extends ChangeNotifier {
  final ProfileRepository _profileRepo;

  ProgressionService(this._profileRepo);

  PlayerModel get player => _profileRepo.player;

  void grantXP(double amount) {
    var p = player;
    double newXp = p.xp + amount;
    int newLevel = p.level;

    while (newXp >= newLevel * 1000) {
      newXp -= newLevel * 1000;
      newLevel++;
      _onLevelUp(newLevel);
    }

    _profileRepo.savePlayer(p.copyWith(
      xp: newXp,
      level: newLevel,
    ));
    notifyListeners();
  }

  void _onLevelUp(int level) {
    grantDNA(50);
    AudioManager().playLevelUp();
    // Logic to trigger UI animation/overlay
  }

  void grantDNA(int amount) {
    _profileRepo.savePlayer(player.copyWith(
      dna: player.dna + amount,
    ));
    notifyListeners();
  }

  void updateLeaguePoints(int change) {
    int newPoints = max(0, player.leaguePoints + change);
    _profileRepo.savePlayer(player.copyWith(
      leaguePoints: newPoints,
    ));
    notifyListeners();
  }

  void recordGameStats({required int massEaten, required int maxMass, required bool wonBR}) {
    final stats = Map<String, int>.from(player.stats);
    stats['totalMassEaten'] = (stats['totalMassEaten'] ?? 0) + massEaten;
    stats['gamesPlayed'] = (stats['gamesPlayed'] ?? 0) + 1;
    stats['maxMass'] = max(stats['maxMass'] ?? 0, maxMass);
    
    grantXP(massEaten * 0.1); // Bonus XP based on mass
    if (wonBR) grantXP(500);

    _profileRepo.savePlayer(player.copyWith(stats: stats));
    notifyListeners();
  }

  bool canClaimDaily() {
    final now = DateTime.now();
    final last = player.lastLoginDate;
    return now.day != last.day || now.month != last.month || now.year != last.year;
  }

  void claimDailyReward() {
    if (!canClaimDaily()) return;

    final now = DateTime.now();
    int newStreak = player.loginStreak + 1;
    if (now.difference(player.lastLoginDate).inHours > 48) {
      newStreak = 1; // Reset streak if missed more than a day
    }

    int reward = 20 * newStreak;
    if (newStreak >= 7) {
      reward = 200;
      // Grant special skin if day 7
      if (!player.ownedSkinIds.contains('royal_skin')) {
         final owned = List<String>.from(player.ownedSkinIds)..add('royal_skin');
         _profileRepo.savePlayer(player.copyWith(ownedSkinIds: owned));
      }
      newStreak = 0; // Reset after full cycle
    }

    grantDNA(reward);
    _profileRepo.savePlayer(player.copyWith(
      lastLoginDate: now,
      loginStreak: newStreak,
    ));
    notifyListeners();
  }
}
