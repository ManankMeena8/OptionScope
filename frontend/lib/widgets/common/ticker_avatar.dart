import 'package:flutter/material.dart';
import 'package:frontend/theme/app_colors.dart';

class TickerAvatar extends StatelessWidget {
  const TickerAvatar({
    super.key,
    required this.ticker,
    this.size = 44,
  });

  final String ticker;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final letter = ticker.isEmpty ? '?' : ticker.substring(0, 1).toUpperCase();

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.32),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            theme.colorScheme.primary.withValues(alpha: 0.22),
            theme.colorScheme.primary.withValues(alpha: 0.08),
          ],
        ),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.18),
        ),
      ),
      child: Text(
        letter,
        style: theme.textTheme.titleMedium?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.36,
        ),
      ),
    );
  }
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.color,
    this.icon,
  });

  final String label;
  final Color? color;
  final IconData? icon;

  factory StatusBadge.signal(String signal) {
    final value = signal.toLowerCase();
    if (value.contains('bullish')) {
      return StatusBadge(
        label: signal,
        color: AppColors.bullish,
        icon: Icons.north_east_rounded,
      );
    }
    if (value.contains('bearish')) {
      return StatusBadge(
        label: signal,
        color: AppColors.bearish,
        icon: Icons.south_east_rounded,
      );
    }
    return StatusBadge(
      label: signal,
      color: AppColors.neutral,
      icon: Icons.remove_rounded,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tint = color ?? theme.colorScheme.primary;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? tint.withValues(alpha: 0.18) : tint.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(color: tint.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: tint),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: tint,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

