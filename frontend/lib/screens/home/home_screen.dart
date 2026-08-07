import 'package:flutter/material.dart';
import 'package:frontend/providers/market_data_provider.dart';
import 'package:frontend/providers/recent_search_provider.dart';
import 'package:frontend/providers/watchlist_provider.dart';
import 'package:frontend/theme/app_colors.dart';
import 'package:frontend/utils/app_routes.dart';
import 'package:frontend/widgets/common/app_card.dart';
import 'package:frontend/widgets/common/fade_in.dart';
import 'package:frontend/widgets/common/section_header.dart';
import 'package:frontend/widgets/common/ticker_avatar.dart';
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
    final isDark = theme.brightness == Brightness.dark;

    final content = ListView(
      padding: AppSpacing.screenWide,
      children: [
        FadeIn(
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              borderRadius: AppRadii.sheet,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [
                        const Color(0xFF12352F),
                        AppColors.graphiteElevated,
                      ]
                    : [
                        const Color(0xFFE6F7F4),
                        Colors.white,
                      ],
              ),
              border: Border.all(
                color: theme.colorScheme.primary.withValues(alpha: 0.12),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Options desk',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Analyze any options chain',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Search a stock or index to open PCR, support/resistance, and scanner views.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TickerSearchBar(
                  onSubmit: (ticker) => _openDashboard(context, ticker),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        FadeIn(
          delay: const Duration(milliseconds: 60),
          child: SectionHeader(
            title: 'Recent searches',
            icon: Icons.history_rounded,
            subtitle: recent.isEmpty ? 'Your recent tickers will appear here' : null,
            action: recent.isEmpty
                ? null
                : TextButton(
                    onPressed: () => context.read<RecentSearchProvider>().clear(),
                    child: const Text('Clear'),
                  ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (recent.isEmpty)
          FadeIn(
            delay: const Duration(milliseconds: 80),
            child: AppCard(
              child: Row(
                children: [
                  Icon(
                    Icons.travel_explore_rounded,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'No recent searches yet. Try AAPL, SPY, or TSLA.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          FadeIn(
            delay: const Duration(milliseconds: 80),
            child: Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: recent.searches
                  .map(
                    (ticker) => ActionChip(
                      avatar: const Icon(Icons.show_chart_rounded, size: 16),
                      label: Text(
                        ticker,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      onPressed: () => _openDashboard(context, ticker),
                    ),
                  )
                  .toList(),
            ),
          ),
        const SizedBox(height: AppSpacing.lg),
        FadeIn(
          delay: const Duration(milliseconds: 100),
          child: SectionHeader(
            title: 'Watchlist preview',
            icon: Icons.bookmark_rounded,
            action: TextButton(
              onPressed: () =>
                  Navigator.of(context).pushNamed(AppRoutes.watchlist),
              child: const Text('View all'),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (watchlist.isEmpty)
          FadeIn(
            delay: const Duration(milliseconds: 120),
            child: EmptyState(
              title: 'Watchlist is empty',
              message: 'Save tickers from the dashboard to track them later.',
              icon: Icons.bookmark_add_outlined,
              actionLabel: 'Open watchlist',
              onAction: () =>
                  Navigator.of(context).pushNamed(AppRoutes.watchlist),
            ),
          )
        else
          ...watchlist.items.take(5).toList().asMap().entries.map(
            (entry) {
              final item = entry.value;
              return FadeIn(
                delay: Duration(milliseconds: 110 + entry.key * 40),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: AppCard(
                    onTap: () => _openDashboard(context, item.ticker),
                    child: Row(
                      children: [
                        Hero(
                          tag: 'ticker-avatar-${item.ticker}',
                          child: TickerAvatar(ticker: item.ticker),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.ticker,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              Text(
                                'Tap to open dashboard',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.arrow_outward_rounded,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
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
