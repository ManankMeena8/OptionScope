import 'package:flutter/foundation.dart';
import 'package:frontend/services/recent_search_service.dart';
import 'package:frontend/utils/validators.dart';

class RecentSearchProvider extends ChangeNotifier {
  RecentSearchProvider(this._service);

  final RecentSearchService _service;

  List<String> _searches = const [];
  bool _loaded = false;

  List<String> get searches => List.unmodifiable(_searches);
  bool get isEmpty => _searches.isEmpty;
  bool get isLoaded => _loaded;

  Future<void> load() async {
    try {
      _searches = await _service.load();
    } catch (error) {
      _searches = const [];
      if (kDebugMode) {
        debugPrint('RecentSearchProvider.load failed: $error');
      }
    } finally {
      _loaded = true;
      notifyListeners();
    }
  }

  Future<void> add(String ticker) async {
    final normalized = Validators.normalizeTicker(ticker);
    if (Validators.ticker(normalized) != null) return;

    _searches = [
      normalized,
      ..._searches.where((item) => item != normalized),
    ].take(12).toList();

    notifyListeners();

    try {
      await _service.save(_searches);
    } catch (error) {
      if (kDebugMode) {
        debugPrint('RecentSearchProvider.save failed: $error');
      }
    }
  }

  Future<void> clear() async {
    _searches = const [];
    notifyListeners();
    await _service.save(const []);
  }
}
