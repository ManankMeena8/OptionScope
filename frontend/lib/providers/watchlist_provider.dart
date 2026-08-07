import 'package:flutter/foundation.dart';
import 'package:frontend/models/watchlist_item.dart';
import 'package:frontend/services/watchlist_service.dart';
import 'package:frontend/utils/validators.dart';
import 'package:frontend/utils/view_state.dart';

class WatchlistProvider extends ChangeNotifier {
  WatchlistProvider(this._service);

  final WatchlistService _service;

  ViewState _state = ViewState.initial;
  List<WatchlistItem> _items = const [];
  String? _errorMessage;

  ViewState get state => _state;
  List<WatchlistItem> get items => List.unmodifiable(_items);
  String? get errorMessage => _errorMessage;
  bool get isEmpty => _items.isEmpty;

  Future<void> load() async {
    _state = ViewState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _items = await _service.load();
      _state = _items.isEmpty ? ViewState.empty : ViewState.ready;
    } catch (error) {
      _state = ViewState.error;
      _errorMessage = 'Unable to load watchlist';
      if (kDebugMode) {
        debugPrint('WatchlistProvider.load failed: $error');
      }
    }
    notifyListeners();
  }

  bool contains(String ticker) {
    final normalized = Validators.normalizeTicker(ticker);
    return _items.any((item) => item.ticker == normalized);
  }

  Future<void> add(String ticker) async {
    final normalized = Validators.normalizeTicker(ticker);
    if (Validators.ticker(normalized) != null) {
      _errorMessage = 'Invalid ticker';
      notifyListeners();
      return;
    }
    if (contains(normalized)) return;

    _items = [
      WatchlistItem(ticker: normalized, addedAt: DateTime.now()),
      ..._items,
    ];
    _state = ViewState.ready;
    await _persist();
    notifyListeners();
  }

  Future<void> remove(String ticker) async {
    final normalized = Validators.normalizeTicker(ticker);
    _items = _items.where((item) => item.ticker != normalized).toList();
    _state = _items.isEmpty ? ViewState.empty : ViewState.ready;
    await _persist();
    notifyListeners();
  }

  Future<void> toggle(String ticker) async {
    if (contains(ticker)) {
      await remove(ticker);
    } else {
      await add(ticker);
    }
  }

  Future<void> _persist() async {
    try {
      await _service.save(_items);
      _errorMessage = null;
    } catch (error) {
      _errorMessage = 'Unable to save watchlist';
      if (kDebugMode) {
        debugPrint('WatchlistProvider.save failed: $error');
      }
    }
  }
}
