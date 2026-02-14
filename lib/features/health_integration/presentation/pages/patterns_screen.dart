import 'package:flutter/material.dart';
import 'package:glucopatch/core/constants/app_colors.dart';
import 'package:glucopatch/shared/widgets/neumorphic_card.dart';

class PatternsScreen extends StatelessWidget {
  const PatternsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackgroundCenter
          : AppColors.background,
      appBar: AppBar(
        title: Text(
          'Patterns Analysis',
          style: TextStyle(color: AppColors.getTextPrimary(isDark)),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: AppColors.getTextPrimary(isDark)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            '🔍 AI Discovered Patterns',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppColors.getTextPrimary(isDark),
            ),
          ),
          const SizedBox(height: 8),
          Divider(color: AppColors.getTextSecondary(isDark).withOpacity(0.2)),
          const SizedBox(height: 24),

          _buildPatternCard(
            isDark: isDark,
            icon: Icons.directions_walk,
            iconColor: AppColors.primaryAccent,
            title: 'Activity Impact',
            description:
                'On days you walk >8,000 steps, your avg glucose is 12 mg/dL lower',
            correlation: 'Correlation: 0.78 (strong)',
            correlationColor: AppColors.success,
          ),
          const SizedBox(height: 20),

          _buildPatternCard(
            isDark: isDark,
            icon: Icons.bedtime,
            iconColor: Colors.purple,
            title: 'Sleep Quality',
            description:
                'After <6h sleep, you average 3.2 spikes vs 1.4 after 7+ hours',
            correlation: 'Correlation: -0.64 (moderate)',
            correlationColor: AppColors.warning,
          ),
          const SizedBox(height: 20),

          _buildPatternCard(
            isDark: isDark,
            icon: Icons.monitor_heart,
            iconColor: AppColors.danger,
            title: 'Stress Indicator',
            description:
                'When HR >95 bpm, glucose rises +15 mg/dL within 30 min',
            correlation: 'Detected: 8 times this month',
            correlationColor: AppColors.danger,
          ),
        ],
      ),
    );
  }

  Widget _buildPatternCard({
    required bool isDark,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String description,
    required String correlation,
    required Color correlationColor,
  }) {
    return NeumorphicCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 24),
              ),
              const SizedBox(width: 16),
              Text(
                title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.getTextPrimary(isDark),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            description,
            style: TextStyle(
              fontSize: 16,
              color: AppColors.getTextSecondary(isDark),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            correlation,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: correlationColor,
            ),
          ),
        ],
      ),
    );
  }
}
