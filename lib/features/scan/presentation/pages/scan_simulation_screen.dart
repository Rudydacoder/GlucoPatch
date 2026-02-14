import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glucopatch/core/constants/app_colors.dart';
import 'package:glucopatch/features/scan/domain/models/scan_state.dart';
import 'package:glucopatch/features/scan/presentation/providers/scan_provider.dart';
import 'package:glucopatch/shared/widgets/neumorphic_card.dart';

class ScanSimulationScreen extends ConsumerWidget {
  const ScanSimulationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scanState = ref.watch(scanProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: scanState.phase == ScanPhase.completed
            ? _buildResultView(context, ref, scanState)
            : _buildProgressView(context, scanState),
      ),
    );
  }

  Widget _buildProgressView(BuildContext context, ScanState state) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          width: 250,
          height: 250,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Rotating/Pulsing Animation Placeholder
              // (In a real app, use AnimationController)
              Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryAccent.withOpacity(0.1),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryAccent.withOpacity(0.2),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
              ),
              CircularProgressIndicator(
                value: state.progress,
                strokeWidth: 10,
                backgroundColor: Colors.grey.withOpacity(0.1),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.primaryAccent,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _getPhaseIcon(state.phase),
                    size: 48,
                    color: AppColors.primaryAccent,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${state.timeRemaining}s',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 40),
        Text(
          state.statusMessage,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Do not remove the patch.',
          style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
      ],
    );
  }

  Widget _buildResultView(
    BuildContext context,
    WidgetRef ref,
    ScanState state,
  ) {
    final rawValue =
        (state.resultValue ?? 0) - (state.environmentalCorrection ?? 0);
    final temp = state.weatherTemperature;
    final humidity = state.weatherHumidity;

    // Calculate breakdown for display
    double tempAdj = 0;
    double humidityAdj = 0;
    if (temp != null && temp > 25) {
      tempAdj = rawValue * (temp - 25) * 0.02;
    }
    if (humidity != null && humidity > 70) {
      humidityAdj = -rawValue * (humidity - 70) * 0.001;
    }

    return NeumorphicCard(
      width: 320,
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle, color: AppColors.success, size: 64),
          const SizedBox(height: 16),
          const Text(
            'Scan Complete',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${state.resultValue?.toStringAsFixed(0)} mg/dL',
            style: const TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryAccent,
            ),
          ),
          const SizedBox(height: 20),

          // Environmental Calibration Card
          if (temp != null && humidity != null)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardSurface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.primaryAccent.withOpacity(0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Environmental Calibration',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  Divider(color: AppColors.textSecondary.withOpacity(0.2)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('🌡️ Temp: ${temp.toStringAsFixed(1)}°C'),
                      Text('💧 Hum: ${humidity.toStringAsFixed(0)}%'),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Adjustments:',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Temp:', style: TextStyle(fontSize: 12)),
                      Text(
                        '${tempAdj >= 0 ? "+" : ""}${tempAdj.toStringAsFixed(1)} mg/dL',
                        style: TextStyle(
                          fontSize: 12,
                          color: tempAdj >= 0
                              ? AppColors.warning
                              : AppColors.success,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Humidity:', style: TextStyle(fontSize: 12)),
                      Text(
                        '${humidityAdj >= 0 ? "+" : ""}${humidityAdj.toStringAsFixed(1)} mg/dL',
                        style: TextStyle(
                          fontSize: 12,
                          color: humidityAdj < 0
                              ? AppColors.success
                              : AppColors.warning,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Divider(color: AppColors.textSecondary.withOpacity(0.2)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Raw:',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                      Text(
                        '${rawValue.toStringAsFixed(0)} mg/dL',
                        style: const TextStyle(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Corrected:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${state.resultValue?.toStringAsFixed(0)} mg/dL',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
            ),

          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryAccent,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Top Done'),
          ),
        ],
      ),
    );
  }

  IconData _getPhaseIcon(ScanPhase phase) {
    switch (phase) {
      case ScanPhase.bioimpedance:
        return Icons.fingerprint;
      case ScanPhase.sweatInduction:
        return Icons.water_drop;
      case ScanPhase.collection:
        return Icons.science; // Flask icon usually, creating visual connection
      case ScanPhase.reaction:
        return Icons.bolt;
      case ScanPhase.processing:
        return Icons.memory;
      case ScanPhase.calibration:
        return Icons.cloud;
      default:
        return Icons.timer;
    }
  }
}
