import 'package:flutter/material.dart';
import 'package:frontend/providers/market_data_provider.dart';
import 'package:frontend/providers/recent_search_provider.dart';
import 'package:frontend/providers/theme_provider.dart';
import 'package:frontend/providers/watchlist_provider.dart';
import 'package:frontend/screens/dashboard/dashboard_screen.dart';
import 'package:frontend/screens/option_chain/option_chain_screen.dart';
import 'package:frontend/screens/scanner/scanner_screen.dart';
import 'package:frontend/screens/shell/main_shell.dart';
import 'package:frontend/screens/splash/splash_screen.dart';
import 'package:frontend/screens/watchlist/watchlist_screen.dart';
import 'package:frontend/services/http_market_data_service.dart';
import 'package:frontend/services/shared_prefs_recent_search_service.dart';
import 'package:frontend/services/shared_prefs_watchlist_service.dart';
import 'package:frontend/theme/app_theme.dart';
import 'package:frontend/utils/app_routes.dart';
import 'package:provider/provider.dart';

class OptionScopeApp extends StatelessWidget {
  const OptionScopeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(
          create: (_) => WatchlistProvider(SharedPrefsWatchlistService())..load(),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              RecentSearchProvider(SharedPrefsRecentSearchService())..load(),
        ),
        ChangeNotifierProvider(
          create: (_) => MarketDataProvider(
            marketDataService: HttpMarketDataService(),
          ),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            title: 'OptionScope',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: themeProvider.themeMode,
            initialRoute: AppRoutes.splash,
            onGenerateRoute: _onGenerateRoute,
          );
        },
      ),
    );
  }

  Route<dynamic>? _onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splash:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const SplashScreen(),
        );
      case AppRoutes.home:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const MainShell(),
        );
      case AppRoutes.watchlist:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const WatchlistScreen(),
        );
      case AppRoutes.dashboard:
        final args = _tickerArgs(settings);
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => DashboardScreen(ticker: args.ticker),
        );
      case AppRoutes.optionChain:
        final args = _tickerArgs(settings);
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => OptionChainScreen(ticker: args.ticker),
        );
      case AppRoutes.scanner:
        final args = _tickerArgs(settings);
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => ScannerScreen(ticker: args.ticker),
        );
      default:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const MainShell(),
        );
    }
  }

  TickerRouteArgs _tickerArgs(RouteSettings settings) {
    final args = settings.arguments;
    if (args is TickerRouteArgs) return args;
    if (args is String) return TickerRouteArgs(ticker: args);
    return const TickerRouteArgs(ticker: '');
  }
}
