import 'dart:convert';

import 'package:cineshelf/models/watchlist_entry.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const String _legacyWatchlistKey = 'cineshelf_watchlist_ids';
  static const String _entriesKey = 'cineshelf_watchlist_entries';
  static const String _darkModeKey = 'cineshelf_dark_mode';

  Future<Map<int, WatchlistEntry>> loadWatchlistEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final rawJson = prefs.getString(_entriesKey);

    if (rawJson != null && rawJson.isNotEmpty) {
      final decoded = jsonDecode(rawJson) as List<dynamic>;
      final map = <int, WatchlistEntry>{};
      for (final item in decoded.whereType<Map<String, dynamic>>()) {
        final entry = WatchlistEntry.fromJson(item);
        map[entry.showId] = entry;
      }
      return map;
    }

    // Eski sürümden kalan ID listesi varsa "İzlenecek" olarak taşı
    final legacyIds = prefs.getStringList(_legacyWatchlistKey) ?? const [];
    final migrated = <int, WatchlistEntry>{};
    for (final rawId in legacyIds) {
      final id = int.tryParse(rawId);
      if (id != null) {
        migrated[id] = WatchlistEntry(showId: id);
      }
    }
    if (migrated.isNotEmpty) {
      await saveWatchlistEntries(migrated);
    }
    return migrated;
  }

  Future<void> saveWatchlistEntries(Map<int, WatchlistEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      entries.values.map((e) => e.toJson()).toList(),
    );
    await prefs.setString(_entriesKey, encoded);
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
