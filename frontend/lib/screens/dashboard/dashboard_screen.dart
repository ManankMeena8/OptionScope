import 'package:flutter/material.dart';
import 'package:frontend/providers/market_data_provider.dart';
import 'package:frontend/providers/watchlist_provider.dart';
import 'package:frontend/theme/app_colors.dart';
import 'package:frontend/utils/app_routes.dart';
import 'package:frontend/utils/formatters.dart';
import 'package:frontend/utils/view_state.dart';
import 'package:frontend/widgets/charts/dual_oi_volume_chart.dart';
import 'package:frontend/widgets/charts/pcr_gauge.dart';
import 'package:frontend/widgets/common/app_card.dart';
import 'package:frontend/widgets/common/fade_in.dart';
import 'package:frontend/widgets/common/metric_tile.dart';
import 'package:frontend/widgets/common/micro_interactions.dart';
import 'package:frontend/widgets/common/nav_action_card.dart';
import 'package:frontend/widgets/common/price_change_text.dart';
import 'package:frontend/widgets/common/section_header.dart';
import 'package:frontend/widgets/common/ticker_avatar.dart';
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
        title: Row(
          children: [
            Hero(
              tag: 'ticker-avatar-$ticker',
              child: TickerAvatar(ticker: ticker, size: 32),
            ),
            const SizedBox(width: AppSpacing.xs),
            Text(ticker),
          ],
        ),
        actions: [
          IconButton(
            tooltip: inWatchlist ? 'Remove from watchlist' : 'Add to watchlist',
            onPressed: () {
              watchlist.toggle(ticker);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    inWatchlist
                        ? '$ticker removed from watchlist'
                        : '$ticker added to watchlist',
                  ),
                ),
              );
            },
            icon: Icon(
              inWatchlist ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              color: inWatchlist ? theme.colorScheme.primary : null,
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: AnimatedContentSwitcher(
          child: KeyedSubtree(
            key: ValueKey(market.state),
            child: switch (market.state) {
              ViewState.loading => const DashboardSkeleton(
                  message: 'Fetching market analytics…',
                ),
              ViewState.error => ErrorState(
                  message:
                      market.errorMessage ?? 'Unable to load dashboard data',
                  onRetry: () => market.load(),
                ),
              _ => RefreshIndicator(
                  onRefresh: () => market.load(),
                  child: ListView(
                  padding: AppSpacing.screenWide,
                  children: [
                    FadeIn(
                      child: AppCard(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            ticker,
                                            style: theme.textTheme.headlineSmall,
                                          ),
                                          const SizedBox(width: AppSpacing.xs),
                                          if (market.state == ViewState.ready)
                                            const PulseDot(size: 8),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        market.optionChain?.quote.shortName ??
                                            'Options analytics dashboard',
                                        style: theme.textTheme.bodyMedium?.copyWith(
                                          color: theme.colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (market.selectedExpiry != null)
                                  StatusBadge(
                                    label: market.selectedExpiry!,
                                    icon: Icons.event_rounded,
                                    color: theme.colorScheme.primary,
                                  ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            AnimatedMetricText(
                              value: Formatters.price(
                                market.optionChain?.quote.currentPrice,
                              ),
                              style: theme.textTheme.displaySmall,
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            if (market.optionChain?.quote.change != null)
                              PriceChangeText(
                                change: market.optionChain!.quote.change,
                                changePercent:
                                    market.optionChain!.quote.changePercent,
                              )
                            else
                              Text(
                                market.state == ViewState.empty
                                    ? 'No option contracts returned for this ticker'
                                    : 'Awaiting quote…',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    const FadeIn(
                      delay: Duration(milliseconds: 40),
                      child: SectionHeader(
                        title: 'Key metrics',
                        subtitle: 'PCR, support, resistance, and signal summary',
                        icon: Icons.insights_rounded,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final wide = constraints.maxWidth >= 640;
                        final tiles = [
                          MetricTile(
                            label: 'Put Call Ratio',
                            icon: Icons.pie_chart_outline_rounded,
                            value: Formatters.pcr(market.pcrResult?.pcr),
                            subtitle: market.pcrResult?.interpretation?.bias ??
                                'Awaiting data',
                            accent: theme.colorScheme.primary,
                          ),
                          MetricTile(
                            label: 'Support',
                            icon: Icons.support_rounded,
                            value: Formatters.price(
                              market.supportResistance?.support.strike,
                            ),
                            subtitle: 'Highest Put OI strike',
                            valueColor: AppColors.bullish,
                            accent: AppColors.bullish,
                          ),
                          MetricTile(
                            label: 'Resistance',
                            icon: Icons.vertical_align_top_rounded,
                            value: Formatters.price(
                              market.supportResistance?.resistance.strike,
                            ),
                            subtitle: 'Highest Call OI strike',
                            valueColor: AppColors.bearish,
                            accent: AppColors.bearish,
                          ),
                          MetricTile(
                            label: 'Scanner Summary',
                            icon: Icons.radar_rounded,
                            value: market.scannerResult?.scannerSummary?.signal ??
                                '—',
                            subtitle: 'Bullish / Bearish / Neutral',
                            accent: theme.colorScheme.tertiary,
                          ),
                        ];

                        if (!wide) {
                          return Column(
                            children: [
                              for (var i = 0; i < tiles.length; i++) ...[
                                FadeIn(
                                  delay: Duration(milliseconds: 60 + i * 40),
                                  child: tiles[i],
                                ),
                                const SizedBox(height: AppSpacing.sm),
                              ],
                            ],
                          );
                        }

                        return GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: AppSpacing.sm,
                          crossAxisSpacing: AppSpacing.sm,
                          childAspectRatio: 1.45,
                          children: tiles,
                        );
                      },
                    ),
                    if (market.optionChain != null &&
                        !(market.optionChain?.isEmpty ?? true)) ...[
                      const SizedBox(height: AppSpacing.md),
                      const FadeIn(
                        delay: Duration(milliseconds: 100),
                        child: SectionHeader(
                          title: 'Visual analytics',
                          subtitle: 'PCR gauge with OI and volume near spot',
                          icon: Icons.candlestick_chart_rounded,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      FadeIn(
                        delay: const Duration(milliseconds: 120),
                        child: PcrGauge(
                          pcr: market.pcrResult?.pcr,
                          bias: market.pcrResult?.interpretation?.bias,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      FadeIn(
                        delay: const Duration(milliseconds: 140),
                        child: DualOiVolumeChart.fromChain(
                          title: 'Open Interest',
                          chain: market.optionChain!,
                          useOpenInterest: true,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      FadeIn(
                        delay: const Duration(milliseconds: 160),
                        child: DualOiVolumeChart.fromChain(
                          title: 'Volume',
                          chain: market.optionChain!,
                          useOpenInterest: false,
                        ),
                      ),
                    ],
                    if (market.state == ViewState.empty) ...[
                      const SizedBox(height: AppSpacing.sm),
                      EmptyState(
                        title: 'Empty option chain',
                        message:
                            'No contracts were returned for $ticker. Try another ticker or expiry.',
                        icon: Icons.candlestick_chart_outlined,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.md),
                    const FadeIn(
                      delay: Duration(milliseconds: 180),
                      child: SectionHeader(
                        title: 'Explore',
                        icon: Icons.explore_outlined,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    FadeIn(
                      delay: const Duration(milliseconds: 200),
                      child: NavActionCard(
                        icon: Icons.table_rows_rounded,
                        title: 'Option Chain',
                        subtitle: 'Calls, puts, OI, volume, and IV by strike',
                        onTap: () => _open(AppRoutes.optionChain),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    FadeIn(
                      delay: const Duration(milliseconds: 220),
                      child: NavActionCard(
                        icon: Icons.radar_rounded,
                        title: 'Scanner',
                        subtitle:
                            'OI build-up, volume spikes, and signal summary',
                        accent: theme.colorScheme.tertiary,
                        onTap: () => _open(AppRoutes.scanner),
                      ),
                    ),
                  ],
                ),
                ),
            },
          ),
        ),
      ),
    );
  }
}
