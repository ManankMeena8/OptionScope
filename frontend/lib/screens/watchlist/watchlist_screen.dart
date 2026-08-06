import 'package:flutter/material.dart';
import 'package:frontend/providers/market_data_provider.dart';
import 'package:frontend/providers/recent_search_provider.dart';
import 'package:frontend/providers/watchlist_provider.dart';
import 'package:frontend/utils/app_routes.dart';
import 'package:frontend/utils/view_state.dart';
import 'package:frontend/widgets/common/app_card.dart';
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
    final controller = TextEditingController();
    final added = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add to watchlist'),
          content: TickerSearchBar(
            onSubmit: (ticker) => Navigator.of(context).pop(ticker),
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
    controller.dispose();

    if (added != null && context.mounted) {
      await context.read<WatchlistProvider>().add(added);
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
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          itemCount: watchlist.items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final item = watchlist.items[index];
            return Dismissible(
              key: ValueKey(item.ticker),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: theme.colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.delete_outline_rounded,
                  color: theme.colorScheme.onErrorContainer,
                ),
              ),
              onDismissed: (_) =>
                  context.read<WatchlistProvider>().remove(item.ticker),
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.ticker,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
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
                    IconButton(
                      tooltip: 'Remove',
                      onPressed: () =>
                          context.read<WatchlistProvider>().remove(item.ticker),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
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
            body,
            Positioned(
              right: 16,
              bottom: 16,
              child: FloatingActionButton(
                onPressed: () => _showAddDialog(context),
                child: const Icon(Icons.add_rounded),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Watchlist')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context),
        child: const Icon(Icons.add_rounded),
      ),
      body: body,
    );
  }
}
