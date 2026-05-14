import 'package:shared_preferences/shared_preferences.dart';

class SkinRepo {
  static const String _ownedSkinsKey = 'owned_skins';
  static const String _equippedSkinKey = 'equipped_skin';
  static const String _dnaKey = 'user_dna';
  static const String _coinsKey = 'user_coins';

  final SharedPreferences _prefs;

  SkinRepo(this._prefs);

  List<String> getOwnedSkins() {
    return _prefs.getStringList(_ownedSkinsKey) ?? ['red', 'blue', 'green', 'purple', 'orange', 'pink', 'teal', 'yellow'];
  }

  String? getEquippedSkin() {
    return _prefs.getString(_equippedSkinKey);
  }

  Future<void> equipSkin(String id) async {
    await _prefs.setString(_equippedSkinKey, id);
  }

  Future<bool> buySkin(String id, int cost, bool isDna) async {
    final currencyKey = isDna ? _dnaKey : _coinsKey;
    int current = _prefs.getInt(currencyKey) ?? (isDna ? 0 : 500);

    if (current >= cost) {
      await _prefs.setInt(currencyKey, current - cost);
      List<String> owned = getOwnedSkins();
      if (!owned.contains(id)) {
        owned.add(id);
        await _prefs.setStringList(_ownedSkinsKey, owned);
      }
      return true;
    }
    return false;
  }

  bool isOwned(String id) {
    return getOwnedSkins().contains(id);
  }

  int getDNA() => _prefs.getInt(_dnaKey) ?? 250; // Default starting DNA
  int getCoins() => _prefs.getInt(_coinsKey) ?? 1000;

  Future<void> addDNA(int amount) async {
    int current = getDNA();
    await _prefs.setInt(_dnaKey, current + amount);
  }
}
