import 'package:flutter/material.dart';
import 'package:frontend/theme/app_colors.dart';
import 'package:frontend/widgets/common/app_card.dart';

class LoadingState extends StatelessWidget {
  const LoadingState({
    super.key,
    this.message = 'Loading…',
  });

  final String message;

  @override
  Widget build(BuildContext context) {
    return DashboardSkeleton(message: message);
  }
}

class ShimmerBox extends StatefulWidget {
  const ShimmerBox({
    super.key,
    this.height = 16,
    this.width,
    this.borderRadius,
  });

  final double height;
  final double? width;
  final BorderRadius? borderRadius;

  @override
  State<ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final base = isDark ? AppColors.slate : const Color(0xFFE2E8F0);
    final highlight = isDark ? AppColors.slateSoft : const Color(0xFFF8FAFC);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: widget.borderRadius ?? AppRadii.chip,
            gradient: LinearGradient(
              begin: Alignment(-1.0 - _controller.value * 2, 0),
              end: Alignment(1.0 + _controller.value * 2, 0),
              colors: [base, highlight, base],
              stops: const [0.25, 0.5, 0.75],
            ),
          ),
        );
      },
    );
  }
}

class DashboardSkeleton extends StatelessWidget {
  const DashboardSkeleton({super.key, this.message = 'Fetching market analytics…'});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: AppSpacing.screenWide,
      children: [
        Text(
          message,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ShimmerBox(height: 18, width: 96),
              const SizedBox(height: AppSpacing.xs),
              const ShimmerBox(height: 14, width: 160),
              const SizedBox(height: AppSpacing.md),
              const ShimmerBox(height: 40, width: 140),
              const SizedBox(height: AppSpacing.xs),
              const ShimmerBox(height: 28, width: 120),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        ...List.generate(
          4,
          (index) => const Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.sm),
            child: AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShimmerBox(height: 14, width: 100),
                  SizedBox(height: AppSpacing.sm),
                  ShimmerBox(height: 28, width: 88),
                  SizedBox(height: AppSpacing.xs),
                  ShimmerBox(height: 12, width: 140),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class OptionChainSkeleton extends StatelessWidget {
  const OptionChainSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: AppSpacing.screen,
      itemCount: 8,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
      itemBuilder: (_, _) => const AppCard(
        padding: AppSpacing.cardCompact,
        child: Row(
          children: [
            Expanded(child: ShimmerBox(height: 34)),
            SizedBox(width: AppSpacing.xs),
            ShimmerBox(height: 34, width: 64),
            SizedBox(width: AppSpacing.xs),
            Expanded(child: ShimmerBox(height: 34)),
          ],
        ),
      ),
    );
  }
}
