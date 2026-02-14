import 'dart:math';
import 'package:glucopatch/features/health_integration/data/services/health_data_service.dart';

class MockHealthDataGenerator {
  final HealthDataService _healthService;
  final Random _random = Random();

  MockHealthDataGenerator(this._healthService);

  Future<void> generateDailyData() async {
    // 1. Steps: 6000 - 12000
    final steps = 6000 + _random.nextInt(6001);
    await _healthService.logSteps(steps);

    // 2. Heart Rate: 60 - 80 bpm (Average)
    final hr = 60 + _random.nextInt(21);
    await _healthService.logHeartRate(hr);

    // 3. Sleep: 6.0 - 9.0 hours
    final sleep = 6.0 + (_random.nextInt(31) / 10.0);
    await _healthService.logSleep(sleep);

    // 4. Activity/Exercise (Optional logs)
    if (_random.nextBool()) {
      // 50% chance of exercise
      // We haven't defined an explicit exercise log method in HealthDataService yet,
      // but we could add it or just log it as active calories if we had that.
      // For now, let's just stick to the requested 3.
    }
  }
}
