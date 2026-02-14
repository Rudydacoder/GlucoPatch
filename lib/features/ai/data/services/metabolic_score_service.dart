import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glucopatch/features/dashboard/domain/models/glucose_reading.dart';

final metabolicScoreProvider = Provider<MetabolicScoreService>((ref) {
  return MetabolicScoreService();
});

class MetabolicScoreService {
  /// Calculates a metabolic score (0-100) based on Time In Range (TIR) and Standard Deviation (SD).
  ///
  /// Formula (Simplified for Demo):
  /// Score = (TIR * 0.7) + ((100 - (SD * 2)) * 0.3)
  /// - TIR: Percentage of time glucose is between 70-140 mg/dL (0.0 to 1.0)
  /// - SD: Standard Deviation of glucose readings (lower is better)
  double calculateScore(List<GlucoseReading> readings) {
    if (readings.isEmpty) return 0.0;

    // 1. Calculate TIR
    int inRangeCount = 0;
    for (var reading in readings) {
      if (reading.value >= 70 && reading.value <= 140) {
        inRangeCount++;
      }
    }
    double tir = inRangeCount / readings.length; // 0.0 to 1.0

    // 2. Calculate Mean
    double sum = readings.fold(0, (prev, element) => prev + element.value);
    double mean = sum / readings.length;

    // 3. Calculate Variance and SD
    double varianceSum = readings.fold(
      0,
      (prev, element) => prev + pow(element.value - mean, 2),
    );
    double variance = varianceSum / readings.length;
    double sd = sqrt(variance);

    // 4. Calculate weighted score
    // TIR contribution (max 70 points)
    double tirScore = tir * 100 * 0.7;

    // Stability contribution (max 30 points)
    // Assuming SD > 50 is very bad (0 points), SD < 10 is excellent (full points)
    double stabilityScore = (100 - (sd * 2)).clamp(0, 100) * 0.3;

    return (tirScore + stabilityScore).clamp(0, 100);
  }

  /// Returns a qualitative rating string based on the score.
  String getRating(double score) {
    if (score >= 90) return 'Optimal';
    if (score >= 75) return 'Good';
    if (score >= 60) return 'Fair';
    return 'Needs Attention';
  }
}
