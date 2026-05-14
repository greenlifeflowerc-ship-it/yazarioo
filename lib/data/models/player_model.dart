import 'package:hive/hive.dart';

part 'player_model.g.dart';

@HiveType(typeId: 0)
class PlayerModel extends HiveObject {
  @HiveField(0)
  String id;
  
  @HiveField(1)
  String name;
  
  @HiveField(2)
  int level;
  
  @HiveField(3)
  double xp;
  
  @HiveField(4)
  int dna;
  
  @HiveField(5)
  int coins;
  
  @HiveField(6)
  String equippedSkinId;
  
  @HiveField(7)
  List<String> ownedSkinIds;
  
  @HiveField(8)
  int leaguePoints;
  
  @HiveField(9)
  int loginStreak;
  
  @HiveField(10)
  DateTime lastLoginDate;
  
  @HiveField(11)
  Map<String, int> stats;

  PlayerModel({
    required this.id,
    required this.name,
    this.level = 1,
    this.xp = 0,
    this.dna = 0,
    this.coins = 0,
    this.equippedSkinId = 'default',
    this.ownedSkinIds = const ['default'],
    this.leaguePoints = 0,
    this.loginStreak = 0,
    required this.lastLoginDate,
    this.stats = const {},
  });

  double get xpToNextLevel => level * 1000.0;

  String get currentLeague {
    if (leaguePoints < 1000) return 'Bronze';
    if (leaguePoints < 2500) return 'Silver';
    if (leaguePoints < 5000) return 'Gold';
    if (leaguePoints < 10000) return 'Diamond';
    return 'Master';
  }

  PlayerModel copyWith({
    String? name,
    int? level,
    double? xp,
    int? dna,
    int? coins,
    String? equippedSkinId,
    List<String>? ownedSkinIds,
    int? leaguePoints,
    int? loginStreak,
    DateTime? lastLoginDate,
    Map<String, int>? stats,
  }) {
    return PlayerModel(
      id: id,
      name: name ?? this.name,
      level: level ?? this.level,
      xp: xp ?? this.xp,
      dna: dna ?? this.dna,
      coins: coins ?? this.coins,
      equippedSkinId: equippedSkinId ?? this.equippedSkinId,
      ownedSkinIds: ownedSkinIds ?? this.ownedSkinIds,
      leaguePoints: leaguePoints ?? this.leaguePoints,
      loginStreak: loginStreak ?? this.loginStreak,
      lastLoginDate: lastLoginDate ?? this.lastLoginDate,
      stats: stats ?? Map.from(this.stats),
    );
  }
}
