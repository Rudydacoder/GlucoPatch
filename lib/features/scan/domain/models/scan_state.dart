enum ScanPhase {
  idle,
  bioimpedance, // 10s
  sweatInduction, // 300s
  collection, // 60s
  reaction, // 120s
  processing, // 60s
  calibration, // 30s
  completed,
  error,
}

class ScanState {
  final ScanPhase phase;
  final int timeRemaining; // Seconds remaining in current phase
  final double progress; // 0.0 to 1.0 for current phase
  final String statusMessage;
  final double? resultValue;
  final double? rawSignal;
  final double? calibrationCorrection;
  final String? smartDetectiveInsight;
  final String? recommendation;

  // New Fields
  final double? weatherTemperature;
  final double? weatherHumidity;
  final double? environmentalCorrection;

  const ScanState({
    this.phase = ScanPhase.idle,
    this.timeRemaining = 0,
    this.progress = 0.0,
    this.statusMessage = 'Ready to Scan',
    this.resultValue,
    this.rawSignal,
    this.calibrationCorrection,
    this.smartDetectiveInsight,
    this.recommendation,
    this.weatherTemperature,
    this.weatherHumidity,
    this.environmentalCorrection,
  });

  ScanState copyWith({
    ScanPhase? phase,
    int? timeRemaining,
    double? progress,
    String? statusMessage,
    double? resultValue,
    double? rawSignal,
    double? calibrationCorrection,
    String? smartDetectiveInsight,
    String? recommendation,
    double? weatherTemperature,
    double? weatherHumidity,
    double? environmentalCorrection,
  }) {
    return ScanState(
      phase: phase ?? this.phase,
      timeRemaining: timeRemaining ?? this.timeRemaining,
      progress: progress ?? this.progress,
      statusMessage: statusMessage ?? this.statusMessage,
      resultValue: resultValue ?? this.resultValue,
      rawSignal: rawSignal ?? this.rawSignal,
      calibrationCorrection:
          calibrationCorrection ?? this.calibrationCorrection,
      smartDetectiveInsight:
          smartDetectiveInsight ?? this.smartDetectiveInsight,
      recommendation: recommendation ?? this.recommendation,
      weatherTemperature: weatherTemperature ?? this.weatherTemperature,
      weatherHumidity: weatherHumidity ?? this.weatherHumidity,
      environmentalCorrection:
          environmentalCorrection ?? this.environmentalCorrection,
    );
  }
}
