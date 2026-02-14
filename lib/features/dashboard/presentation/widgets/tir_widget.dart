import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glucopatch/core/constants/app_colors.dart';
import 'package:glucopatch/features/dashboard/domain/models/glucose_reading.dart';
import 'package:glucopatch/features/dashboard/presentation/providers/glucose_provider.dart';
import 'package:glucopatch/shared/widgets/neumorphic_card.dart';

class TIRWidget extends ConsumerWidget {
  const TIRWidget({super.key});

  @override
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(glucoseHistoryProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return historyAsync.when(
      data: (readings) {
        final tir = _calculateTIR(readings);
        return NeumorphicCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Time in Range (Today)',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: AppColors.getTextPrimary(isDark),
                    ),
                  ),
                  Text(
                    '${tir['in_range']?.toStringAsFixed(0)}% ⭐',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.getTextPrimary(isDark),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildProgressBar(
                '70-140 mg/dL',
                tir['in_range']!,
                AppColors.success,
                isDark,
              ),
              _buildProgressBar(
                '140-180 mg/dL',
                tir['elevated']!,
                AppColors.warning,
                isDark,
              ),
              _buildProgressBar(
                '<70 or >180',
                tir['critical']!,
                AppColors.danger,
                isDark,
              ),
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Goal: 70%',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.getTextSecondary(isDark),
                    ),
                  ),
                  Text(
                    'Best: ${tir['best']}% (${tir['best_date']})',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.getTextSecondary(isDark),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
      loading: () => const NeumorphicCard(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (err, stack) => NeumorphicCard(
        padding: const EdgeInsets.all(16),
        child: Text('Error loading TIR: $err'),
      ),
    );
  }

  Widget _buildProgressBar(
    String label,
    double percentage,
    Color color,
    bool isDark,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          // Bar
          Expanded(
            flex: 2,
            child: Stack(
              children: [
                Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withOpacity(0.1)
                        : Colors.grey[200], // Background track
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: (percentage / 100).clamp(0.0, 1.0),
                  child: Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(4),
                      boxShadow: [
                        BoxShadow(
                          color: color.withOpacity(0.4),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Label
          Expanded(
            flex: 1,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.getTextSecondary(isDark),
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // Percentage
          Text(
            '(${(percentage * 0.24).toStringAsFixed(1)}h)',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.getTextPrimary(isDark),
            ),
          ),
        ],
      ),
    );
  }

  Map<String, dynamic> _calculateTIR(List<GlucoseReading> readings) {
    if (readings.isEmpty) {
      // Dummy values as requested by user for empty state
      return {
        'in_range': 72.0,
        'elevated': 21.0,
        'critical': 7.0,
        'best': 82.0,
        'best_date': 'Jan 15',
      };
    }

    int inRange = readings.where((r) => r.value >= 70 && r.value <= 140).length;
    int elevated = readings
        .where((r) => r.value > 140 && r.value <= 180)
        .length;
    int critical = readings.where((r) => r.value < 70 || r.value > 180).length;

    double total = readings.length.toDouble();

    return {
      'in_range': (inRange / total) * 100,
      'elevated': (elevated / total) * 100,
      'critical': (critical / total) * 100,
      'best': 82.0, // Mock for now
      'best_date': 'Jan 15',
    };
  }
}
