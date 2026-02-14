import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glucopatch/core/constants/app_colors.dart';
import 'package:glucopatch/features/dashboard/domain/models/glucose_reading.dart';
import 'package:glucopatch/features/dashboard/presentation/providers/glucose_provider.dart';
import 'package:glucopatch/features/dashboard/presentation/widgets/glucose_chart.dart';
import 'package:glucopatch/features/dashboard/presentation/widgets/glucose_dial.dart';
import 'package:glucopatch/features/dashboard/presentation/widgets/trend_indicator.dart';
import 'package:glucopatch/features/gamification/presentation/widgets/health_score_card.dart';
import 'package:glucopatch/features/dashboard/presentation/widgets/tir_widget.dart';

import 'package:glucopatch/features/scan/presentation/pages/scan_simulation_screen.dart';
import 'package:glucopatch/features/scan/presentation/providers/scan_provider.dart';
import 'package:glucopatch/features/device/presentation/pages/device_scan_screen.dart';
import 'package:glucopatch/features/dashboard/presentation/pages/meal_entry_screen.dart';
import 'package:glucopatch/features/medication/presentation/pages/medication_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Real Data from DB
    final latestReadingAsync = ref.watch(latestReadingProvider);
    final currentReading =
        latestReadingAsync.value ??
        GlucoseReading.mock(110, GlucoseTrend.stable);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),
          const SizedBox(height: 32),
          Center(child: GlucoseDial(reading: currentReading)),
          const SizedBox(height: 32),
          TrendIndicator(
            trend: currentReading.trend,
            tirPercent: 0.85, // 85% TIR
          ),
          const SizedBox(height: 32),
          const TIRWidget(),
          const SizedBox(height: 32),
          const GlucoseChart(),
          const SizedBox(height: 32),
          const HealthScoreCard(),
          const SizedBox(height: 32), // Bottom padding
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello, User',
              style: TextStyle(
                color: AppColors.getTextSecondary(isDark),
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Your Metabolism',
              style: TextStyle(
                color: AppColors.getTextPrimary(isDark),
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        _buildScanButton(context),
        IconButton(
          icon: const Icon(Icons.restaurant, color: AppColors.primaryAccent),
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => const MealEntryScreen()),
            );
          },
        ),
        IconButton(
          icon: Icon(
            Icons.bluetooth,
            color: AppColors.getTextSecondary(isDark),
          ),
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => const DeviceScanScreen()),
            );
          },
        ),
        IconButton(
          icon: const Icon(Icons.medication, color: AppColors.primaryAccent),
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => const MedicationScreen()),
            );
          },
        ),
      ],
    );
  }

  Widget _buildScanButton(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        return GestureDetector(
          onTap: () {
            ref.read(scanProvider.notifier).startScan();
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const ScanSimulationScreen(),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.primaryAccent,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryAccent.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Row(
              children: [
                Icon(Icons.nfc, color: Colors.white),
                SizedBox(width: 8),
                Text(
                  'Scan Now',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
