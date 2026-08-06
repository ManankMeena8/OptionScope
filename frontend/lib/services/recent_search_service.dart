/// Local recent-search persistence contract.
abstract class RecentSearchService {
  Future<List<String>> load();

  Future<void> save(List<String> tickers);
}
