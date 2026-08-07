import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:frontend/theme/app_colors.dart';
import 'package:frontend/utils/formatters.dart';
import 'package:frontend/widgets/common/app_card.dart';

/// Circular PCR gauge inspired by fintech analytics desks.
class PcrGauge extends StatelessWidget {
  const PcrGauge({
    super.key,
    required this.pcr,
    this.bias,
    this.size = 168,
  });

  final double? pcr;
  final String? bias;
  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final value = (pcr ?? 0).clamp(0, 2.5).toDouble();
    final progress = (value / 2.5).clamp(0.0, 1.0);
    final color = _biasColor(bias, value);

    return AppCard(
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.speed_rounded, size: 18, color: theme.colorScheme.primary),
              const SizedBox(width: AppSpacing.xs),
              Text(
                'PCR Gauge',
                style: theme.textTheme.titleSmall,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: size,
            height: size * 0.72,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (context, animated, _) {
                return CustomPaint(
                  painter: _GaugePainter(
                    progress: animated,
                    color: color,
                    trackColor: theme.colorScheme.surfaceContainerHighest,
                  ),
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.only(top: size * 0.18),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            Formatters.pcr(pcr),
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: color,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            bias ?? 'Neutral',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Put OI ÷ Call OI',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Color _biasColor(String? bias, double value) {
    final label = (bias ?? '').toLowerCase();
    if (label.contains('bull')) return AppColors.bullish;
    if (label.contains('bear')) return AppColors.bearish;
    if (value > 1.2) return AppColors.bullish;
    if (value < 0.7) return AppColors.bearish;
    return AppColors.neutral;
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter({
    required this.progress,
    required this.color,
    required this.trackColor,
  });

  final double progress;
  final Color color;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.92);
    final radius = math.min(size.width / 2, size.height) - 8;
    const start = math.pi;
    const sweep = math.pi;

    final track = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    final arc = Paint()
      ..shader = SweepGradient(
        startAngle: start,
        endAngle: start + sweep,
        colors: [
          color.withValues(alpha: 0.35),
          color,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      start,
      sweep,
      false,
      track,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      start,
      sweep * progress,
      false,
      arc,
    );
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
