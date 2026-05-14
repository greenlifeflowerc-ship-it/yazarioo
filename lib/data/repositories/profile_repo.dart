import 'package:hive_flutter/hive_flutter.dart';
import '../models/player_model.dart';
import 'package:uuid/uuid.dart';

class ProfileRepository {
  static const String _boxName = 'player_profile';
  late Box<PlayerModel> _box;

  Future<void> init() async {
    if (!Hive.isAdapterRegistered(0)) {
      // Hive.registerAdapter(PlayerModelAdapter()); // This would be generated
    }
    _box = await Hive.openBox<PlayerModel>(_boxName);
    
    if (_box.isEmpty) {
      final newPlayer = PlayerModel(
        id: const Uuid().v4(),
        name: 'Player ${1000 + (DateTime.now().millisecond)}',
        lastLoginDate: DateTime.now(),
      );
      await _box.put('current', newPlayer);
    }
  }

  PlayerModel get player => _box.get('current')!;

  Future<void> savePlayer(PlayerModel player) async {
    await _box.put('current', player);
  }

  // In a real app, this would sync with Firestore
  Future<void> syncWithCloud() async {
    // Sync logic here
  }
}
