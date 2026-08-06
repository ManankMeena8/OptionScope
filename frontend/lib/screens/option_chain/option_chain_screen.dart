import 'package:flutter/material.dart';
import 'package:frontend/models/option_chain.dart';
import 'package:frontend/models/option_contract.dart';
import 'package:frontend/providers/market_data_provider.dart';
import 'package:frontend/utils/formatters.dart';
import 'package:frontend/utils/view_state.dart';
import 'package:frontend/widgets/common/app_card.dart';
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
            PopupMenuButton<String>(
              tooltip: 'Expiry',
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
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Text(
                      market.selectedExpiry ?? 'Expiry',
                      style: theme.textTheme.labelLarge,
                    ),
                    const Icon(Icons.arrow_drop_down_rounded),
                  ],
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: switch (market.state) {
          ViewState.loading => const LoadingState(
              message: 'Loading option chain…',
            ),
          ViewState.error => ErrorState(
              message: market.errorMessage ?? 'Unable to load option chain',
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
    );
  }
}

class _OptionChainTable extends StatelessWidget {
  const _OptionChainTable({required this.chain});

  final OptionChain chain;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rows = chain.chain.isNotEmpty
        ? chain.chain
        : <OptionChainRow>[];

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
            subtitle:
                '${rows.length} strikes · ${Formatters.price(chain.quote.currentPrice)} underlying',
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'CALL',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  'STRIKE',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Expanded(
                  child: Text(
                    'PUT',
                    textAlign: TextAlign.right,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.tertiary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            itemCount: rows.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final row = rows[index];
              return AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                child: Row(
                  children: [
                    Expanded(child: _SideMetrics(contract: row.call)),
                    SizedBox(
                      width: 72,
                      child: Text(
                        Formatters.price(row.strike),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Expanded(child: _SideMetrics(contract: row.put, alignEnd: true)),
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
    this.alignEnd = false,
  });

  final OptionContract? contract;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final align = alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start;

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
          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 2),
        Text(
          'OI ${Formatters.compact(contract!.openInterest)} · Vol ${Formatters.compact(contract!.volume)}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
