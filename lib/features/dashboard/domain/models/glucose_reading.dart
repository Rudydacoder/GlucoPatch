enum GlucoseTrend { rising, falling, stable }

class GlucoseReading {
  final double value; // mg/dL
  final DateTime timestamp;
  final GlucoseTrend trend;
  final bool isPredicted;

  const GlucoseReading({
    required this.value,
    required this.timestamp,
    required this.trend,
    this.isPredicted = false,
  });

  // Factory for mock data
  factory GlucoseReading.mock(double value, GlucoseTrend trend) {
    return GlucoseReading(
      value: value,
      timestamp: DateTime.now(),
      trend: trend,
    );
  }
}
