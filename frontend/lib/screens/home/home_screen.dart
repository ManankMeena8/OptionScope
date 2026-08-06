import 'package:flutter/material.dart';
import 'package:frontend/providers/market_data_provider.dart';
import 'package:frontend/providers/recent_search_provider.dart';
import 'package:frontend/providers/watchlist_provider.dart';
import 'package:frontend/utils/app_routes.dart';
import 'package:frontend/widgets/common/app_card.dart';
import 'package:frontend/widgets/common/section_header.dart';
import 'package:frontend/widgets/common/ticker_search_bar.dart';
import 'package:frontend/widgets/states/empty_state.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.embedded = false});

  final bool embedded;

  void _openDashboard(BuildContext context, String ticker) {
    final recent = context.read<RecentSearchProvider>();
    final market = context.read<MarketDataProvider>();

    recent.add(ticker);
    market.selectTicker(ticker);

    Navigator.of(context).pushNamed(
      AppRoutes.dashboard,
      arguments: TickerRouteArgs(ticker: ticker),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final recent = context.watch<RecentSearchProvider>();
    final watchlist = context.watch<WatchlistProvider>();

    final content = ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Text(
          'Analyze any options chain',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Search a stock or index to open PCR, support/resistance, and scanner views.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 20),
        TickerSearchBar(onSubmit: (ticker) => _openDashboard(context, ticker)),
        const SizedBox(height: 28),
        SectionHeader(
          title: 'Recent searches',
          subtitle: recent.isEmpty ? 'Your recent tickers will appear here' : null,
          action: recent.isEmpty
              ? null
              : TextButton(
                  onPressed: () => context.read<RecentSearchProvider>().clear(),
                  child: const Text('Clear'),
                ),
        ),
        const SizedBox(height: 12),
        if (recent.isEmpty)
          const AppCard(
            child: Text('No recent searches yet. Try AAPL, SPY, or TSLA.'),
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: recent.searches
                .map(
                  (ticker) => ActionChip(
                    label: Text(ticker),
                    avatar: const Icon(Icons.history_rounded, size: 18),
                    onPressed: () => _openDashboard(context, ticker),
                  ),
                )
                .toList(),
          ),
        const SizedBox(height: 28),
        SectionHeader(
          title: 'Watchlist preview',
          action: TextButton(
            onPressed: () {
              if (embedded) {
                // Parent shell handles tab switch when used standalone route.
                Navigator.of(context).pushNamed(AppRoutes.watchlist);
              } else {
                Navigator.of(context).pushNamed(AppRoutes.watchlist);
              }
            },
            child: const Text('View all'),
          ),
        ),
        const SizedBox(height: 12),
        if (watchlist.isEmpty)
          EmptyState(
            title: 'Watchlist is empty',
            message: 'Save tickers from the dashboard to track them later.',
            icon: Icons.bookmark_add_outlined,
            actionLabel: 'Browse watchlist',
            onAction: () => Navigator.of(context).pushNamed(AppRoutes.watchlist),
          )
        else
          ...watchlist.items.take(5).map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: AppCard(
                    onTap: () => _openDashboard(context, item.ticker),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor:
                              theme.colorScheme.primary.withValues(alpha: 0.12),
                          child: Text(
                            item.ticker.substring(0, 1),
                            style: TextStyle(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            item.ticker,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ],
    );

    if (embedded) {
      return SafeArea(child: content);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('OptionScope')),
      body: content,
    );
  }
}
