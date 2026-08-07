/// Named routes used across OptionScope.
abstract final class AppRoutes {
  static const String splash = '/';
  static const String home = '/home';
  static const String watchlist = '/watchlist';
  static const String dashboard = '/dashboard';
  static const String optionChain = '/option-chain';
  static const String scanner = '/scanner';
}

/// Arguments passed when opening ticker-scoped screens.
class TickerRouteArgs {
  const TickerRouteArgs({
    required this.ticker,
    this.expiry,
  });

  final String ticker;
  final String? expiry;
}
