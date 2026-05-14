import 'package:flutter/material.dart';

enum GraphicsQuality { low, medium, high }

class GameSettings {
  // Controls
  bool stopOnRelease;
  bool directionOnTouch;
  Offset splitButtonPos;
  Offset ejectButtonPos;

  // Audio
  bool gameSound;
  bool gameMusic;
  double sfxVolume;
  double musicVolume;

  // Display
  bool showCellNames;
  bool showMass;
  bool showMinimap;
  bool showLeaderboard;
  GraphicsQuality graphicsQuality;

  // Network
  String preferredRegion;

  GameSettings({
    this.stopOnRelease = true,
    this.directionOnTouch = false,
    this.splitButtonPos = const Offset(0.8, 0.8),
    this.ejectButtonPos = const Offset(0.8, 0.6),
    this.gameSound = true,
    this.gameMusic = true,
    this.sfxVolume = 0.8,
    this.musicVolume = 0.5,
    this.showCellNames = true,
    this.showMass = true,
    this.showMinimap = true,
    this.showLeaderboard = true,
    this.graphicsQuality = GraphicsQuality.medium,
    this.preferredRegion = 'Auto',
  });

  GameSettings copyWith({
    bool? stopOnRelease,
    bool? directionOnTouch,
    Offset? splitButtonPos,
    Offset? ejectButtonPos,
    bool? gameSound,
    bool? gameMusic,
    double? sfxVolume,
    double? musicVolume,
    bool? showCellNames,
    bool? showMass,
    bool? showMinimap,
    bool? showLeaderboard,
    GraphicsQuality? graphicsQuality,
    String? preferredRegion,
  }) {
    return GameSettings(
      stopOnRelease: stopOnRelease ?? this.stopOnRelease,
      directionOnTouch: directionOnTouch ?? this.directionOnTouch,
      splitButtonPos: splitButtonPos ?? this.splitButtonPos,
      ejectButtonPos: ejectButtonPos ?? this.ejectButtonPos,
      gameSound: gameSound ?? this.gameSound,
      gameMusic: gameMusic ?? this.gameMusic,
      sfxVolume: sfxVolume ?? this.sfxVolume,
      musicVolume: musicVolume ?? this.musicVolume,
      showCellNames: showCellNames ?? this.showCellNames,
      showMass: showMass ?? this.showMass,
      showMinimap: showMinimap ?? this.showMinimap,
      showLeaderboard: showLeaderboard ?? this.showLeaderboard,
      graphicsQuality: graphicsQuality ?? this.graphicsQuality,
      preferredRegion: preferredRegion ?? this.preferredRegion,
    );
  }
}
