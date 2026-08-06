import 'package:flutter/material.dart';
import 'package:frontend/theme/app_colors.dart';
import 'package:frontend/utils/formatters.dart';

class PriceChangeText extends StatelessWidget {
  const PriceChangeText({
    super.key,
    required this.change,
    this.changePercent,
  });

  final double? change;
  final double? changePercent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final value = change ?? 0;
    final color = value > 0
        ? AppColors.bullish
        : value < 0
            ? AppColors.bearish
            : theme.colorScheme.onSurfaceVariant;

    final percentText = changePercent == null
        ? ''
        : ' (${Formatters.percent(changePercent)})';

    return Text(
      '${Formatters.change(change)}$percentText',
      style: theme.textTheme.bodyMedium?.copyWith(
        color: color,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
