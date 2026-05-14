import 'dart:convert';

class CellData {
  final String id;
  final double x;
  final double y;
  final double mass;
  final int color;
  final String name;
  final String? skinId;

  CellData({
    required this.id,
    required this.x,
    required this.y,
    required this.mass,
    required this.color,
    required this.name,
    this.skinId,
  });

  factory CellData.fromJson(Map<String, dynamic> json) => CellData(
        id: json['id'],
        x: (json['x'] as num).toDouble(),
        y: (json['y'] as num).toDouble(),
        mass: (json['mass'] as num).toDouble(),
        color: json['color'],
        name: json['name'],
        skinId: json['skinId'],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'x': x,
        'y': y,
        'mass': mass,
        'color': color,
        'name': name,
        'skinId': skinId,
      };
}

class PelletData {
  final String id;
  final double x;
  final double y;
  final int color;

  PelletData({required this.id, required this.x, required this.y, required this.color});

  factory PelletData.fromJson(Map<String, dynamic> json) => PelletData(
        id: json['id'],
        x: (json['x'] as num).toDouble(),
        y: (json['y'] as num).toDouble(),
        color: json['color'],
      );
}

class WorldUpdatePacket {
  final List<CellData> cells;
  final List<PelletData> pellets;

  WorldUpdatePacket({required this.cells, required this.pellets});

  factory WorldUpdatePacket.fromJson(Map<String, dynamic> json) {
    return WorldUpdatePacket(
      cells: (json['cells'] as List).map((e) => CellData.fromJson(e)).toList(),
      pellets: (json['pellets'] as List).map((e) => PelletData.fromJson(e)).toList(),
    );
  }
}

class LeaderboardEntry {
  final String name;
  final double mass;
  final bool isSelf;

  LeaderboardEntry({required this.name, required this.mass, this.isSelf = false});

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) => LeaderboardEntry(
        name: json['name'],
        mass: (json['mass'] as num).toDouble(),
        isSelf: json['isSelf'] ?? false,
      );
}

class LeaderboardPacket {
  final List<LeaderboardEntry> entries;

  LeaderboardPacket({required this.entries});

  factory LeaderboardPacket.fromJson(Map<String, dynamic> json) {
    return LeaderboardPacket(
      entries: (json['entries'] as List).map((e) => LeaderboardEntry.fromJson(e)).toList(),
    );
  }
}
