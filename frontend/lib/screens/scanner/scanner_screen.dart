import 'package:flutter/material.dart';
import 'package:frontend/models/scanner_result.dart';
import 'package:frontend/providers/market_data_provider.dart';
import 'package:frontend/theme/app_colors.dart';
import 'package:frontend/utils/formatters.dart';
import 'package:frontend/utils/view_state.dart';
import 'package:frontend/widgets/common/app_card.dart';
import 'package:frontend/widgets/common/fade_in.dart';
import 'package:frontend/widgets/common/metric_tile.dart';
import 'package:frontend/widgets/common/section_header.dart';
import 'package:frontend/widgets/common/ticker_avatar.dart';
import 'package:frontend/widgets/states/empty_state.dart';
import 'package:frontend/widgets/states/error_state.dart';
import 'package:frontend/widgets/states/loading_state.dart';
import 'package:provider/provider.dart';

class ScannerScreen extends StatefulWidget {
  const ScannerScreen({super.key, required this.ticker});

  final String ticker;

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final market = context.read<MarketDataProvider>();
      if (market.ticker != widget.ticker) {
        market.selectTicker(widget.ticker);
      }
      market.load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final market = context.watch<MarketDataProvider>();
    final scanner = market.scannerResult;
    final ticker = Formatters.ticker(widget.ticker);

    return Scaffold(
      appBar: AppBar(title: Text('$ticker Scanner')),
      body: SafeArea(
        child: AnimatedContentSwitcher(
          child: KeyedSubtree(
            key: ValueKey(market.state),
            child: switch (market.state) {
              ViewState.loading => const DashboardSkeleton(
                  message: 'Running scanner…',
                ),
              ViewState.error => ErrorState(
                  message:
                      market.errorMessage ?? 'Unable to load scanner results',
                  onRetry: () => market.load(),
                ),
              ViewState.empty || ViewState.initial => EmptyState(
                  title: 'No scanner results',
                  message:
                      'No scanner signals were returned for $ticker. Try another ticker or expiry.',
                  icon: Icons.radar_rounded,
                ),
              ViewState.ready => ListView(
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
                                Icon(
                                  Icons.sensors_rounded,
                                  color: theme.colorScheme.primary,
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Text(
                                  'Market bias',
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              scanner?.scannerSummary?.signal ?? 'Neutral',
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: _signalColor(
                                  scanner?.scannerSummary?.signal,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            StatusBadge.signal(
                              scanner?.scannerSummary?.signal ?? 'Neutral',
                            ),
                            if (scanner?.scannerSummary?.signals.isNotEmpty ??
                                false) ...[
                              const SizedBox(height: AppSpacing.md),
                              ...scanner!.scannerSummary!.signals.map(
                                (signal) => Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 8,
                                        height: 8,
                                        margin: const EdgeInsets.only(top: 6),
                                        decoration: BoxDecoration(
                                          color: theme.colorScheme.primary,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.xs),
                                      Expanded(
                                        child: Text(
                                          signal,
                                          style: theme.textTheme.bodyMedium,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    const SectionHeader(
                      title: 'Highlights',
                      icon: Icons.star_outline_rounded,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    MetricTile(
                      label: 'Highest Call OI',
                      icon: Icons.call_made_rounded,
                      accent: AppColors.callAccent,
                      value: Formatters.price(scanner?.highestCallOI?.strike),
                      subtitle:
                          'OI ${Formatters.compact(scanner?.highestCallOI?.openInterest)}',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    MetricTile(
                      label: 'Highest Put OI',
                      icon: Icons.call_received_rounded,
                      accent: AppColors.putAccent,
                      value: Formatters.price(scanner?.highestPutOI?.strike),
                      subtitle:
                          'OI ${Formatters.compact(scanner?.highestPutOI?.openInterest)}',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    MetricTile(
                      label: 'Highest Volume',
                      icon: Icons.bar_chart_rounded,
                      value: Formatters.price(scanner?.highestVolume?.strike),
                      subtitle:
                          'Vol ${Formatters.compact(scanner?.highestVolume?.volume)}',
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    SectionHeader(
                      title: 'Volume spikes',
                      icon: Icons.flash_on_rounded,
                      subtitle: '${scanner?.volumeSpikes.length ?? 0} detected',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (scanner?.volumeSpikes.isEmpty ?? true)
                      const AppCard(
                        child: Text('No volume spikes detected.'),
                      )
                    else
                      ...scanner!.volumeSpikes.take(8).map(
                            (item) => Padding(
                              padding:
                                  const EdgeInsets.only(bottom: AppSpacing.xs),
                              child: _HighlightRow(
                                item: item,
                                kind: 'Volume',
                                valueLabel:
                                    'Vol ${Formatters.compact(item.volume)}',
                              ),
                            ),
                          ),
                    const SizedBox(height: AppSpacing.md),
                    SectionHeader(
                      title: 'OI build-up',
                      icon: Icons.layers_rounded,
                      subtitle: '${scanner?.oiBuildups.length ?? 0} detected',
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (scanner?.oiBuildups.isEmpty ?? true)
                      const AppCard(
                        child: Text('No OI build-up detected.'),
                      )
                    else
                      ...scanner!.oiBuildups.take(8).map(
                            (item) => Padding(
                              padding:
                                  const EdgeInsets.only(bottom: AppSpacing.xs),
                              child: _HighlightRow(
                                item: item,
                                kind: 'OI',
                                valueLabel:
                                    'OI ${Formatters.compact(item.openInterest)}',
                              ),
                            ),
                          ),
                  ],
                ),
            },
          ),
        ),
      ),
    );
  }

  Color _signalColor(String? signal) {
    final value = (signal ?? '').toLowerCase();
    if (value.contains('bullish')) return AppColors.bullish;
    if (value.contains('bearish')) return AppColors.bearish;
    return AppColors.neutral;
  }
}

class _HighlightRow extends StatelessWidget {
  const _HighlightRow({
    required this.item,
    required this.kind,
    required this.valueLabel,
  });

  final ContractHighlight item;
  final String kind;
  final String valueLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCall = item.type.toUpperCase() == 'CALL';
    final tint = isCall ? AppColors.callAccent : AppColors.putAccent;

    return AppCard(
      padding: AppSpacing.cardCompact,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: tint.withValues(alpha: 0.12),
              borderRadius: AppRadii.chip,
            ),
            child: Text(
              item.type,
              style: theme.textTheme.labelMedium?.copyWith(
                color: tint,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Strike ${Formatters.price(item.strike)}',
                  style: theme.textTheme.titleSmall,
                ),
                Text(
                  '$kind · $valueLabel',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
