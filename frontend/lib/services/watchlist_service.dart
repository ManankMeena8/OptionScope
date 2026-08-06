import 'package:frontend/models/watchlist_item.dart';

/// Local watchlist persistence contract (SharedPreferences in MVP).
abstract class WatchlistService {
  Future<List<WatchlistItem>> load();

  Future<void> save(List<WatchlistItem> items);
}
