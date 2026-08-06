import 'package:flutter/material.dart';
import 'package:frontend/providers/market_data_provider.dart';
import 'package:frontend/providers/watchlist_provider.dart';
import 'package:frontend/theme/app_colors.dart';
import 'package:frontend/utils/app_routes.dart';
import 'package:frontend/utils/formatters.dart';
import 'package:frontend/utils/view_state.dart';
import 'package:frontend/widgets/common/app_card.dart';
import 'package:frontend/widgets/common/metric_tile.dart';
import 'package:frontend/widgets/common/price_change_text.dart';
import 'package:frontend/widgets/common/section_header.dart';
import 'package:frontend/widgets/states/empty_state.dart';
import 'package:frontend/widgets/states/error_state.dart';
import 'package:frontend/widgets/states/loading_state.dart';
import 'package:provider/provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, required this.ticker});

  final String ticker;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final market = context.read<MarketDataProvider>();
      market.selectTicker(widget.ticker);
      market.load();
    });
  }

  void _open(String route) {
    Navigator.of(context).pushNamed(
      route,
      arguments: TickerRouteArgs(ticker: widget.ticker),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final market = context.watch<MarketDataProvider>();
    final watchlist = context.watch<WatchlistProvider>();
    final ticker = Formatters.ticker(widget.ticker);
    final inWatchlist = watchlist.contains(ticker);

    return Scaffold(
      appBar: AppBar(
        title: Text(ticker),
        actions: [
          IconButton(
            tooltip: inWatchlist ? 'Remove from watchlist' : 'Add to watchlist',
            onPressed: () => watchlist.toggle(ticker),
            icon: Icon(
              inWatchlist ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: switch (market.state) {
          ViewState.loading => const LoadingState(
              message: 'Fetching market analytics…',
            ),
          ViewState.error => ErrorState(
              message: market.errorMessage ?? 'Unable to load dashboard data',
              onRetry: () => market.load(),
            ),
          _ => ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ticker,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        market.optionChain?.quote.shortName ??
                            'Options analytics dashboard',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        Formatters.price(market.optionChain?.quote.currentPrice),
                        style: theme.textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -1,
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (market.optionChain?.quote.change != null)
                        PriceChangeText(
                          change: market.optionChain!.quote.change,
                          changePercent: market.optionChain!.quote.changePercent,
                        )
                      else
                        Text(
                          market.state == ViewState.empty
                              ? 'No option contracts returned for this ticker'
                              : 'Loading quote…',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      if (market.selectedExpiry != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Expiry ${market.selectedExpiry}',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const SectionHeader(
                  title: 'Key metrics',
                  subtitle: 'PCR, support, resistance, and OI highlights',
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth >= 640;
                    final tiles = [
                      MetricTile(
                        label: 'Put Call Ratio',
                        value: Formatters.pcr(market.pcrResult?.pcr),
                        subtitle:
                            market.pcrResult?.interpretation?.bias ?? 'Awaiting data',
                      ),
                      MetricTile(
                        label: 'Support',
                        value: Formatters.price(
                          market.supportResistance?.support.strike,
                        ),
                        subtitle: 'Highest Put OI strike',
                        valueColor: AppColors.bullish,
                      ),
                      MetricTile(
                        label: 'Resistance',
                        value: Formatters.price(
                          market.supportResistance?.resistance.strike,
                        ),
                        subtitle: 'Highest Call OI strike',
                        valueColor: AppColors.bearish,
                      ),
                      MetricTile(
                        label: 'Scanner Summary',
                        value:
                            market.scannerResult?.scannerSummary?.signal ?? '—',
                        subtitle: 'Bullish / Bearish / Neutral',
                      ),
                    ];

                    if (!wide) {
                      return Column(
                        children: [
                          for (final tile in tiles) ...[
                            tile,
                            const SizedBox(height: 10),
                          ],
                        ],
                      );
                    }

                    return GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 1.55,
                      children: tiles,
                    );
                  },
                ),
                const SizedBox(height: 16),
                if (market.state == ViewState.empty)
                  EmptyState(
                    title: 'Empty option chain',
                    message:
                        'No contracts were returned for $ticker. Try another ticker or expiry.',
                    icon: Icons.candlestick_chart_outlined,
                  ),
                const SizedBox(height: 8),
                const SectionHeader(title: 'Explore'),
                const SizedBox(height: 12),
                _NavCard(
                  icon: Icons.table_rows_rounded,
                  title: 'Option Chain',
                  subtitle: 'Calls, puts, OI, volume, and IV by strike',
                  onTap: () => _open(AppRoutes.optionChain),
                ),
                const SizedBox(height: 10),
                _NavCard(
                  icon: Icons.radar_rounded,
                  title: 'Scanner',
                  subtitle: 'OI build-up, volume spikes, and signal summary',
                  onTap: () => _open(AppRoutes.scanner),
                ),
              ],
            ),
        },
      ),
    );
  }
}

class _NavCard extends StatelessWidget {
  const _NavCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: theme.colorScheme.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
