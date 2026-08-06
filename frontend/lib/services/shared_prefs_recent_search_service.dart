import 'package:frontend/services/recent_search_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefsRecentSearchService implements RecentSearchService {
  SharedPrefsRecentSearchService({SharedPreferences? preferences})
      : _preferences = preferences;

  static const _storageKey = 'optionscope_recent_searches';
  static const _maxItems = 12;

  SharedPreferences? _preferences;

  Future<SharedPreferences> get _prefs async =>
      _preferences ??= await SharedPreferences.getInstance();

  @override
  Future<List<String>> load() async {
    final prefs = await _prefs;
    return prefs.getStringList(_storageKey) ?? const [];
  }

  @override
  Future<void> save(List<String> tickers) async {
    final prefs = await _prefs;
    final normalized = <String>[];
    for (final ticker in tickers) {
      final value = ticker.trim().toUpperCase();
      if (value.isEmpty || normalized.contains(value)) continue;
      normalized.add(value);
      if (normalized.length >= _maxItems) break;
    }
    await prefs.setStringList(_storageKey, normalized);
  }
}
