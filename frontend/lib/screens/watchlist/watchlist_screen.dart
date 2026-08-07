import 'package:flutter/material.dart';
import 'package:frontend/providers/market_data_provider.dart';
import 'package:frontend/providers/recent_search_provider.dart';
import 'package:frontend/providers/watchlist_provider.dart';
import 'package:frontend/theme/app_colors.dart';
import 'package:frontend/utils/app_routes.dart';
import 'package:frontend/utils/view_state.dart';
import 'package:frontend/widgets/common/app_card.dart';
import 'package:frontend/widgets/common/fade_in.dart';
import 'package:frontend/widgets/common/ticker_avatar.dart';
import 'package:frontend/widgets/common/ticker_search_bar.dart';
import 'package:frontend/widgets/states/empty_state.dart';
import 'package:frontend/widgets/states/error_state.dart';
import 'package:frontend/widgets/states/loading_state.dart';
import 'package:provider/provider.dart';

class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({super.key, this.embedded = false});

  final bool embedded;

  void _openDashboard(BuildContext context, String ticker) {
    context.read<RecentSearchProvider>().add(ticker);
    context.read<MarketDataProvider>().selectTicker(ticker);
    Navigator.of(context).pushNamed(
      AppRoutes.dashboard,
      arguments: TickerRouteArgs(ticker: ticker),
    );
  }

  Future<void> _showAddDialog(BuildContext context) async {
    final added = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add to watchlist'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Enter a stock or index symbol to save.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: AppSpacing.md),
              TickerSearchBar(
                autofocus: true,
                onSubmit: (ticker) => Navigator.of(context).pop(ticker),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );

    if (added != null && context.mounted) {
      await context.read<WatchlistProvider>().add(added);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$added added to watchlist')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final watchlist = context.watch<WatchlistProvider>();

    Widget body;
    switch (watchlist.state) {
      case ViewState.loading:
      case ViewState.initial:
        body = const LoadingState(message: 'Loading watchlist…');
      case ViewState.error:
        body = ErrorState(
          message: watchlist.errorMessage ?? 'Unable to load watchlist',
          onRetry: () => context.read<WatchlistProvider>().load(),
        );
      case ViewState.empty:
        body = EmptyState(
          title: 'No saved tickers',
          message: 'Add stocks or indexes you want to revisit quickly.',
          icon: Icons.bookmark_border_rounded,
          actionLabel: 'Add ticker',
          onAction: () => _showAddDialog(context),
        );
      case ViewState.ready:
        body = ListView.separated(
          padding: AppSpacing.screenWide,
          itemCount: watchlist.items.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) {
            final item = watchlist.items[index];
            return FadeIn(
              delay: Duration(milliseconds: index * 35),
              child: Dismissible(
                key: ValueKey(item.ticker),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.errorContainer,
                    borderRadius: AppRadii.card,
                  ),
                  child: Icon(
                    Icons.delete_outline_rounded,
                    color: theme.colorScheme.onErrorContainer,
                  ),
                ),
                onDismissed: (_) {
                  context.read<WatchlistProvider>().remove(item.ticker);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${item.ticker} removed')),
                  );
                },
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
                              'Swipe to remove · Tap to analyze',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Remove',
                        onPressed: () async {
                          await context
                              .read<WatchlistProvider>()
                              .remove(item.ticker);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('${item.ticker} removed'),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
    }

    if (embedded) {
      return SafeArea(
        child: Stack(
          children: [
            AnimatedContentSwitcher(child: KeyedSubtree(
              key: ValueKey(watchlist.state),
              child: body,
            )),
            Positioned(
              right: 16,
              bottom: 16,
              child: FloatingActionButton.extended(
                onPressed: () => _showAddDialog(context),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add'),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Watchlist')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDialog(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add'),
      ),
      body: AnimatedContentSwitcher(
        child: KeyedSubtree(
          key: ValueKey(watchlist.state),
          child: body,
        ),
      ),
    );
  }
}
