import 'dart:convert';

import 'package:frontend/models/watchlist_item.dart';
import 'package:frontend/services/watchlist_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefsWatchlistService implements WatchlistService {
  SharedPrefsWatchlistService({SharedPreferences? preferences})
      : _preferences = preferences;

  static const _storageKey = 'optionscope_watchlist';

  SharedPreferences? _preferences;

  Future<SharedPreferences> get _prefs async =>
      _preferences ??= await SharedPreferences.getInstance();

  @override
  Future<List<WatchlistItem>> load() async {
    final prefs = await _prefs;
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) return const [];

    final decoded = jsonDecode(raw);
    if (decoded is! List) return const [];

    return decoded
        .whereType<Map<String, dynamic>>()
        .map(WatchlistItem.fromJson)
        .toList();
  }

  @override
  Future<void> save(List<WatchlistItem> items) async {
    final prefs = await _prefs;
    final payload = jsonEncode(items.map((e) => e.toJson()).toList());
    await prefs.setString(_storageKey, payload);
  }
}
