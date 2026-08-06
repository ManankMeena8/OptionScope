import 'package:flutter/material.dart';
import 'package:frontend/providers/market_data_provider.dart';
import 'package:frontend/theme/app_colors.dart';
import 'package:frontend/utils/formatters.dart';
import 'package:frontend/utils/view_state.dart';
import 'package:frontend/widgets/common/app_card.dart';
import 'package:frontend/widgets/common/metric_tile.dart';
import 'package:frontend/widgets/common/section_header.dart';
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
        child: switch (market.state) {
          ViewState.loading => const LoadingState(
              message: 'Running scanner…',
            ),
          ViewState.error => ErrorState(
              message: market.errorMessage ?? 'Unable to load scanner results',
              onRetry: () => market.load(),
            ),
          ViewState.empty || ViewState.initial => EmptyState(
              title: 'No scanner results',
              message:
                  'No scanner signals were returned for $ticker. Try another ticker or expiry.',
              icon: Icons.radar_rounded,
            ),
          ViewState.ready => ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Scanner summary',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        scanner?.scannerSummary?.signal ?? 'Neutral',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: _signalColor(
                            scanner?.scannerSummary?.signal,
                          ),
                        ),
                      ),
                      if (scanner?.scannerSummary?.signals.isNotEmpty ?? false) ...[
                        const SizedBox(height: 12),
                        ...scanner!.scannerSummary!.signals.map(
                          (signal) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.circle,
                                  size: 8,
                                  color: theme.colorScheme.primary,
                                ),
                                const SizedBox(width: 8),
                                Expanded(child: Text(signal)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const SectionHeader(title: 'Highlights'),
                const SizedBox(height: 12),
                MetricTile(
                  label: 'Highest Call OI',
                  value: Formatters.price(scanner?.highestCallOI?.strike),
                  subtitle:
                      'OI ${Formatters.compact(scanner?.highestCallOI?.openInterest)}',
                ),
                const SizedBox(height: 10),
                MetricTile(
                  label: 'Highest Put OI',
                  value: Formatters.price(scanner?.highestPutOI?.strike),
                  subtitle:
                      'OI ${Formatters.compact(scanner?.highestPutOI?.openInterest)}',
                ),
                const SizedBox(height: 10),
                MetricTile(
                  label: 'Highest Volume',
                  value: Formatters.price(scanner?.highestVolume?.strike),
                  subtitle:
                      'Vol ${Formatters.compact(scanner?.highestVolume?.volume)}',
                ),
                const SizedBox(height: 20),
                SectionHeader(
                  title: 'Volume spikes',
                  subtitle: '${scanner?.volumeSpikes.length ?? 0} detected',
                ),
                const SizedBox(height: 12),
                if (scanner?.volumeSpikes.isEmpty ?? true)
                  const AppCard(child: Text('No volume spikes detected.'))
                else
                  ...scanner!.volumeSpikes.take(8).map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: AppCard(
                            child: Text(
                              '${item.type} ${Formatters.price(item.strike)} · Vol ${Formatters.compact(item.volume)}',
                            ),
                          ),
                        ),
                      ),
                const SizedBox(height: 12),
                SectionHeader(
                  title: 'OI build-up',
                  subtitle: '${scanner?.oiBuildups.length ?? 0} detected',
                ),
                const SizedBox(height: 12),
                if (scanner?.oiBuildups.isEmpty ?? true)
                  const AppCard(child: Text('No OI build-up detected.'))
                else
                  ...scanner!.oiBuildups.take(8).map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: AppCard(
                            child: Text(
                              '${item.type} ${Formatters.price(item.strike)} · OI ${Formatters.compact(item.openInterest)}',
                            ),
                          ),
                        ),
                      ),
              ],
            ),
        },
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
