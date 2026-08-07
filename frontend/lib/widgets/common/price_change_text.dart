import 'package:flutter/material.dart';
import 'package:frontend/theme/app_colors.dart';
import 'package:frontend/utils/formatters.dart';

class PriceChangeText extends StatelessWidget {
  const PriceChangeText({
    super.key,
    required this.change,
    this.changePercent,
    this.compact = false,
  });

  final double? change;
  final double? changePercent;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final value = change ?? 0;
    final positive = value > 0;
    final negative = value < 0;
    final color = positive
        ? AppColors.bullish
        : negative
            ? AppColors.bearish
            : theme.colorScheme.onSurfaceVariant;
    final soft = positive
        ? AppColors.bullishSoft
        : negative
            ? AppColors.bearishSoft
            : theme.colorScheme.surfaceContainerHighest;

    final percentText = changePercent == null
        ? ''
        : '  ${Formatters.percent(changePercent)}';

    final label = '${Formatters.change(change)}$percentText';

    if (compact) {
      return Text(
        label,
        style: theme.textTheme.labelLarge?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: theme.brightness == Brightness.dark
            ? color.withValues(alpha: 0.16)
            : soft,
        borderRadius: AppRadii.chip,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            positive
                ? Icons.trending_up_rounded
                : negative
                    ? Icons.trending_down_rounded
                    : Icons.trending_flat_rounded,
            size: 16,
            color: color,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
