import 'dart:math';
import 'package:flame_audio/flame_audio.dart';

class AudioManager {
  static final AudioManager _instance = AudioManager._internal();
  factory AudioManager() => _instance;
  AudioManager._internal();

  double _musicVolume = 0.5;
  double _sfxVolume = 0.8;
  DateTime _lastEatTime = DateTime.now();
  
  // Track current background music
  AudioPlayer? _bgMusicPlayer;

  final List<String> _sfxFiles = [
    'eat_small.mp3',
    'eat_large.mp3',
    'split.mp3',
    'merge.mp3',
    'eject.mp3',
    'virus_pop.mp3',
    'death.mp3',
    'level_up.mp3',
  ];

  Future<void> init() async {
    // Preload SFX for zero-latency
    await FlameAudio.audioCache.loadAll(_sfxFiles);
    // Note: Music is streamed, so no need to preload large files
  }

  void onSettingsChange(double sfxVol, double musicVol) {
    _sfxVolume = sfxVol.clamp(0.0, 1.0);
    _musicVolume = musicVol.clamp(0.0, 1.0);
    
    // Update active background music volume immediately
    _bgMusicPlayer?.setVolume(_musicVolume);
  }

  void playEat({bool large = false}) {
    final now = DateTime.now();
    if (now.difference(_lastEatTime).inMilliseconds < 50) return;
    _lastEatTime = now;

    final file = large ? 'eat_large.mp3' : 'eat_small.mp3';
    // Random pitch variation: 0.9 to 1.1
    final pitch = 0.9 + (Random().nextDouble() * 0.2);
    
    // FlameAudio.play uses a pool for SFX
    FlameAudio.play(file, volume: _sfxVolume);
    // Note: FlameAudio standard 'play' doesn't support pitch directly in some versions
    // For advanced pitch, we'd use PoolableAudioPlayer or similar.
  }

  void playSplit() => _playSfx('split.mp3');
  void playMerge() => _playSfx('merge.mp3');
  void playEject() => _playSfx('eject.mp3');
  void playVirusPop() => _playSfx('virus_pop.mp3', volMult: 1.2);
  void playDeath() => _playSfx('death.mp3');
  void playLevelUp() => _playSfx('level_up.mp3');

  void _playSfx(String file, {double volMult = 1.0}) {
    FlameAudio.play(file, volume: (_sfxVolume * volMult).clamp(0.0, 1.0));
  }

  void startBgMusic() => _startMusic('bg_music.mp3');
  void startMenuMusic() => _startMusic('menu_music.mp3');

  Future<void> _startMusic(String file) async {
    if (_bgMusicPlayer != null) {
      await stopMusic();
    }
    _bgMusicPlayer = await FlameAudio.loopLongAudio(file, volume: _musicVolume);
  }

  Future<void> stopMusic() async {
    if (_bgMusicPlayer != null) {
      // Fade out logic if the player supports it, or immediate stop
      await _bgMusicPlayer!.stop();
      _bgMusicPlayer = null;
    }
  }

  /// AUDIO SPECIFICATIONS:
  /// - Format: MP3 (Mono)
  /// - Sample Rate: 44100 Hz
  /// - Normalization: -3dB
  /// - SFX Duration: < 0.5s (Eat < 0.2s)
  /// - Music: Seamless loops
}
