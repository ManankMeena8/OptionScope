import 'package:flutter/material.dart';
import 'package:frontend/models/option_chain.dart';
import 'package:frontend/models/option_contract.dart';
import 'package:frontend/providers/market_data_provider.dart';
import 'package:frontend/theme/app_colors.dart';
import 'package:frontend/utils/formatters.dart';
import 'package:frontend/utils/view_state.dart';
import 'package:frontend/widgets/common/app_card.dart';
import 'package:frontend/widgets/common/fade_in.dart';
import 'package:frontend/widgets/common/micro_interactions.dart';
import 'package:frontend/widgets/common/section_header.dart';
import 'package:frontend/widgets/states/empty_state.dart';
import 'package:frontend/widgets/states/error_state.dart';
import 'package:frontend/widgets/states/loading_state.dart';
import 'package:provider/provider.dart';

class OptionChainScreen extends StatefulWidget {
  const OptionChainScreen({super.key, required this.ticker});

  final String ticker;

  @override
  State<OptionChainScreen> createState() => _OptionChainScreenState();
}

class _OptionChainScreenState extends State<OptionChainScreen> {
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
    final chain = market.optionChain;
    final ticker = Formatters.ticker(widget.ticker);

    return Scaffold(
      appBar: AppBar(
        title: Text('$ticker Chain'),
        actions: [
          if (chain != null && chain.expiryDates.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: PopupMenuButton<String>(
                tooltip: 'Select expiry',
                initialValue: market.selectedExpiry,
                onSelected: (value) {
                  market.selectExpiry(value);
                  market.load(expiry: value);
                },
                itemBuilder: (context) => chain.expiryDates
                    .map(
                      (expiry) => PopupMenuItem<String>(
                        value: expiry,
                        child: Text(expiry),
                      ),
                    )
                    .toList(),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: AppRadii.chip,
                  ),
                  child: Row(
                    children: [
                      Text(
                        market.selectedExpiry ?? 'Expiry',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Icon(
                        Icons.arrow_drop_down_rounded,
                        color: theme.colorScheme.primary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: AnimatedContentSwitcher(
          child: KeyedSubtree(
            key: ValueKey(market.state),
            child: switch (market.state) {
              ViewState.loading => const OptionChainSkeleton(),
              ViewState.error => ErrorState(
                  message:
                      market.errorMessage ?? 'Unable to load option chain',
                  onRetry: () => market.load(),
                ),
              ViewState.empty || ViewState.initial => EmptyState(
                  title: 'No option chain data',
                  message:
                      'No contracts were returned for $ticker. Try another expiry or ticker.',
                  icon: Icons.view_column_outlined,
                ),
              ViewState.ready => _OptionChainTable(chain: chain!),
            },
          ),
        ),
      ),
    );
  }
}

class _OptionChainTable extends StatelessWidget {
  const _OptionChainTable({required this.chain});

  final OptionChain chain;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rows = chain.chain.isNotEmpty ? chain.chain : <OptionChainRow>[];
    final spot = chain.quote.currentPrice ?? 0;
    final maxCallOi = rows
        .map((r) => r.call?.openInterest ?? 0)
        .fold<double>(0, (a, b) => a > b ? a : b);
    final maxPutOi = rows
        .map((r) => r.put?.openInterest ?? 0)
        .fold<double>(0, (a, b) => a > b ? a : b);

    if (rows.isEmpty) {
      return const EmptyState(
        title: 'Empty option chain',
        message: 'No contracts were returned for this expiry.',
        icon: Icons.hourglass_empty_rounded,
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: SectionHeader(
            title: 'Strike board',
            icon: Icons.grid_on_rounded,
            subtitle:
                '${rows.length} strikes · Spot ${Formatters.price(chain.quote.currentPrice)}',
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'CALL',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: AppColors.callAccent,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  'STRIKE',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Expanded(
                  child: Text(
                    'PUT',
                    textAlign: TextAlign.right,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: AppColors.putAccent,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            itemCount: rows.length,
            separatorBuilder: (_, _) => const SizedBox(height: 6),
            itemBuilder: (context, index) {
              final row = rows[index];
              final nearMoney = (row.strike - spot).abs() <= (spot * 0.01);
              final callIntensity = maxCallOi <= 0
                  ? 0.0
                  : (row.call?.openInterest ?? 0) / maxCallOi;
              final putIntensity = maxPutOi <= 0
                  ? 0.0
                  : (row.put?.openInterest ?? 0) / maxPutOi;
              return AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                borderColor: nearMoney
                    ? theme.colorScheme.primary.withValues(alpha: 0.45)
                    : null,
                color: nearMoney
                    ? theme.colorScheme.primary.withValues(alpha: 0.05)
                    : null,
                child: Row(
                  children: [
                    Expanded(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: OiHeatColor.forIntensity(
                            callIntensity,
                            isCall: true,
                          ),
                          borderRadius: AppRadii.chip,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 4,
                          ),
                          child: _SideMetrics(contract: row.call, isCall: true),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 78,
                      child: Column(
                        children: [
                          Text(
                            Formatters.price(row.strike),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (nearMoney)
                            Text(
                              'ATM',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: OiHeatColor.forIntensity(
                            putIntensity,
                            isCall: false,
                          ),
                          borderRadius: AppRadii.chip,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 4,
                          ),
                          child: _SideMetrics(
                            contract: row.put,
                            isCall: false,
                            alignEnd: true,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SideMetrics extends StatelessWidget {
  const _SideMetrics({
    required this.contract,
    required this.isCall,
    this.alignEnd = false,
  });

  final OptionContract? contract;
  final bool isCall;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final align = alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start;
    final accent = isCall ? AppColors.callAccent : AppColors.putAccent;

    if (contract == null) {
      return Column(
        crossAxisAlignment: align,
        children: [
          Text('—', style: theme.textTheme.bodyMedium),
        ],
      );
    }

    return Column(
      crossAxisAlignment: align,
      children: [
        Text(
          Formatters.price(contract!.lastPrice),
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w800,
            color: accent,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'OI ${Formatters.compact(contract!.openInterest)}',
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          'Vol ${Formatters.compact(contract!.volume)} · IV ${(contract!.impliedVolatility * 100).toStringAsFixed(1)}%',
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
