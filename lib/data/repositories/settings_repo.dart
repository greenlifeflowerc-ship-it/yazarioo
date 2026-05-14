import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/game_settings.dart';
import '../../game/audio/audio_manager.dart';

class SettingsRepository extends ChangeNotifier {
  final SharedPreferences _prefs;
  late GameSettings _settings;

  SettingsRepository(this._prefs) {
    _loadSettings();
  }

  GameSettings get settings => _settings;

  void _loadSettings() {
    _settings = GameSettings(
      stopOnRelease: _prefs.getBool('stopOnRelease') ?? true,
      directionOnTouch: _prefs.getBool('directionOnTouch') ?? false,
      splitButtonPos: Offset(
        _prefs.getDouble('splitButtonX') ?? 0.85,
        _prefs.getDouble('splitButtonY') ?? 0.75,
      ),
      ejectButtonPos: Offset(
        _prefs.getDouble('ejectButtonX') ?? 0.85,
        _prefs.getDouble('ejectButtonY') ?? 0.55,
      ),
      gameSound: _prefs.getBool('gameSound') ?? true,
      gameMusic: _prefs.getBool('gameMusic') ?? true,
      sfxVolume: _prefs.getDouble('sfxVolume') ?? 0.8,
      musicVolume: _prefs.getDouble('musicVolume') ?? 0.5,
      showCellNames: _prefs.getBool('showCellNames') ?? true,
      showMass: _prefs.getBool('showMass') ?? true,
      showMinimap: _prefs.getBool('showMinimap') ?? true,
      showLeaderboard: _prefs.getBool('showLeaderboard') ?? true,
      graphicsQuality: GraphicsQuality.values[_prefs.getInt('graphicsQuality') ?? 1],
      preferredRegion: _prefs.getString('preferredRegion') ?? 'Auto',
    );
    
    // Initialize audio volumes from loaded settings
    _syncAudio();
  }

  Future<void> updateSettings(GameSettings newSettings) async {
    _settings = newSettings;
    notifyListeners();
    _syncAudio();

    await _prefs.setBool('stopOnRelease', _settings.stopOnRelease);
    await _prefs.setBool('directionOnTouch', _settings.directionOnTouch);
    await _prefs.setDouble('splitButtonX', _settings.splitButtonPos.dx);
    await _prefs.setDouble('splitButtonY', _settings.splitButtonPos.dy);
    await _prefs.setDouble('ejectButtonX', _settings.ejectButtonPos.dx);
    await _prefs.setDouble('ejectButtonY', _settings.ejectButtonPos.dy);
    await _prefs.setBool('gameSound', _settings.gameSound);
    await _prefs.setBool('gameMusic', _settings.gameMusic);
    await _prefs.setDouble('sfxVolume', _settings.sfxVolume);
    await _prefs.setDouble('musicVolume', _settings.musicVolume);
    await _prefs.setBool('showCellNames', _settings.showCellNames);
    await _prefs.setBool('showMass', _settings.showMass);
    await _prefs.setBool('showMinimap', _settings.showMinimap);
    await _prefs.setBool('showLeaderboard', _settings.showLeaderboard);
    await _prefs.setInt('graphicsQuality', _settings.graphicsQuality.index);
    await _prefs.setString('preferredRegion', _settings.preferredRegion);
  }

  void _syncAudio() {
    AudioManager().onSettingsChange(
      _settings.gameSound ? _settings.sfxVolume : 0.0,
      _settings.gameMusic ? _settings.musicVolume : 0.0,
    );
  }
}
