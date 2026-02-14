import 'package:flutter/material.dart';
import 'package:glucopatch/core/constants/app_colors.dart';
import 'package:glucopatch/features/dashboard/domain/models/glucose_reading.dart';
import 'package:glucopatch/shared/widgets/neumorphic_card.dart';

class TrendIndicator extends StatelessWidget {
  final GlucoseTrend trend;
  final double tirPercent; // Time In Range %

  const TrendIndicator({
    super.key,
    required this.trend,
    required this.tirPercent,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      children: [
        Expanded(
          child: NeumorphicCard(
            height: 100,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(_getTrendIcon(), size: 32, color: _getTrendColor()),
                const SizedBox(height: 8),
                Text(
                  _getTrendText(),
                  style: TextStyle(
                    color: _getTrendColor(),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: NeumorphicCard(
            height: 100,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${(tirPercent * 100).toInt()}%',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.success,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Time in Range',
                  style: TextStyle(
                    color: AppColors.getTextSecondary(isDark),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  IconData _getTrendIcon() {
    switch (trend) {
      case GlucoseTrend.rising:
        return Icons.trending_up;
      case GlucoseTrend.falling:
        return Icons.trending_down;
      case GlucoseTrend.stable:
        return Icons.trending_flat;
    }
  }

  Color _getTrendColor() {
    switch (trend) {
      case GlucoseTrend.rising:
        return AppColors.warning;
      case GlucoseTrend.falling:
        return AppColors
            .primaryAccent; // Or warning depending on context, keeping it simple
      case GlucoseTrend.stable:
        return AppColors.success;
    }
  }

  String _getTrendText() {
    switch (trend) {
      case GlucoseTrend.rising:
        return 'Rising';
      case GlucoseTrend.falling:
        return 'Falling';
      case GlucoseTrend.stable:
        return 'Stable';
    }
  }
}
