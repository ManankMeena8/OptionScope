import 'package:flutter/material.dart';
import 'package:frontend/models/option_chain.dart';
import 'package:frontend/theme/app_colors.dart';
import 'package:frontend/utils/formatters.dart';
import 'package:frontend/widgets/common/app_card.dart';

class StrikeBarPoint {
  const StrikeBarPoint({
    required this.strike,
    required this.callValue,
    required this.putValue,
  });

  final double strike;
  final double callValue;
  final double putValue;
}

/// Dual call/put bar chart for OI or volume near spot.
class DualOiVolumeChart extends StatelessWidget {
  const DualOiVolumeChart({
    super.key,
    required this.title,
    required this.points,
    required this.valueLabel,
    this.icon = Icons.bar_chart_rounded,
  });

  final String title;
  final List<StrikeBarPoint> points;
  final String valueLabel;
  final IconData icon;

  factory DualOiVolumeChart.fromChain({
    required String title,
    required OptionChain chain,
    required bool useOpenInterest,
    int maxBars = 9,
  }) {
    final spot = chain.quote.currentPrice ?? 0;
    final rows = [...chain.chain]
      ..sort((a, b) => (a.strike - spot).abs().compareTo((b.strike - spot).abs()));

    final nearest = rows.take(maxBars).toList()
      ..sort((a, b) => a.strike.compareTo(b.strike));

    final points = nearest
        .map(
          (row) => StrikeBarPoint(
            strike: row.strike,
            callValue: useOpenInterest
                ? (row.call?.openInterest ?? 0)
                : (row.call?.volume ?? 0),
            putValue: useOpenInterest
                ? (row.put?.openInterest ?? 0)
                : (row.put?.volume ?? 0),
          ),
        )
        .toList();

    return DualOiVolumeChart(
      title: title,
      points: points,
      valueLabel: useOpenInterest ? 'Open interest' : 'Volume',
      icon: useOpenInterest ? Icons.layers_rounded : Icons.graphic_eq_rounded,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (points.isEmpty) {
      return AppCard(
        child: Text(
          'No $valueLabel data available',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    final maxValue = points
        .map((p) => p.callValue > p.putValue ? p.callValue : p.putValue)
        .fold<double>(1, (prev, value) => value > prev ? value : prev);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: theme.colorScheme.primary),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(title, style: theme.textTheme.titleSmall),
              ),
              _LegendDot(color: AppColors.callAccent, label: 'Call'),
              const SizedBox(width: AppSpacing.sm),
              _LegendDot(color: AppColors.putAccent, label: 'Put'),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '$valueLabel near spot',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 168,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final point in points)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: _StrikePairBars(
                        point: point,
                        maxValue: maxValue,
                      ),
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

class _StrikePairBars extends StatelessWidget {
  const _StrikePairBars({
    required this.point,
    required this.maxValue,
  });

  final StrikeBarPoint point;
  final double maxValue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final callH = (point.callValue / maxValue).clamp(0.04, 1.0);
    final putH = (point.putValue / maxValue).clamp(0.04, 1.0);

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: callH),
                  duration: const Duration(milliseconds: 700),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) {
                    return FractionallySizedBox(
                      heightFactor: value,
                      alignment: Alignment.bottomCenter,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(6),
                          ),
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              AppColors.callAccent.withValues(alpha: 0.55),
                              AppColors.callAccent,
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 3),
              Expanded(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: putH),
                  duration: const Duration(milliseconds: 780),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) {
                    return FractionallySizedBox(
                      heightFactor: value,
                      alignment: Alignment.bottomCenter,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(6),
                          ),
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              AppColors.putAccent.withValues(alpha: 0.55),
                              AppColors.putAccent,
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          Formatters.compact(point.strike),
          style: theme.textTheme.labelSmall?.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
