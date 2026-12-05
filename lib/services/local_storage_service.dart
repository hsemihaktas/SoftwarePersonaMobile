import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const String _watchlistKey = 'cineshelf_watchlist_ids';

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
}
