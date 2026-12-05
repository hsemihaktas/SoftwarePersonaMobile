import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const String _watchlistKey = 'cineshelf_watchlist_ids';
  static const String _darkModeKey = 'cineshelf_dark_mode';

  Future<Set<int>> loadWatchlistIds() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_watchlistKey) ?? const [];
    return stored.map(int.tryParse).whereType<int>().toSet();
  }

  Future<void> saveWatchlistIds(Set<int> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _watchlistKey,
      ids.map((id) => id.toString()).toList(),
    );
  }

  Future<bool> loadDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_darkModeKey) ?? false;
  }

  Future<void> saveDarkMode(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, isDark);
  }
}
