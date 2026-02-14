// import 'package:health/health.dart';
import 'dart:developer';

class HealthKitService {
  // Use the static configure method if needed, usually Health() singleton works
  // final Health health = Health();

  Future<void> requestPermissions() async {
    // final types = [
    //   HealthDataType.STEPS,
    //   HealthDataType.HEART_RATE,
    //   HealthDataType.SLEEP_ASLEEP,
    //   HealthDataType.BLOOD_GLUCOSE, // For export
    // ];

    // // Check if we need to configure keys for Android in AndroidManifest (already assumed done or user task)
    // // Requesting permissions for both reading and writing (if needed)
    // // blood glucose is likely write, others read.
    // final permissions = [
    //   HealthDataAccess.READ,
    //   HealthDataAccess.READ,
    //   HealthDataAccess.READ,
    //   HealthDataAccess.READ_WRITE,
    // ];

    // await health.requestAuthorization(types, permissions: permissions);
    log('HealthKitService: requestPermissions called (Stubbed for Windows)');
  }

  Future<void> writeGlucoseReading(double value) async {
    // // Value in mg/dL
    // await health.writeHealthData(
    //   value: value,
    //   type: HealthDataType.BLOOD_GLUCOSE,
    //   startTime: DateTime.now(),
    //   endTime: DateTime.now(),
    //   unit: HealthDataUnit.MILLIGRAM_PER_DECILITER,
    // );
    log(
      'HealthKitService: writeGlucoseReading called with $value (Stubbed for Windows)',
    );
  }

  Future<int> getStepsToday() async {
    // final now = DateTime.now();
    // final midnight = DateTime(now.year, now.month, now.day);

    // // health package specific: getTotalStepsInInterval is often simpler for steps
    // final steps = await health.getTotalStepsInInterval(midnight, now);
    // return steps ?? 0;
    log('HealthKitService: getStepsToday called (Stubbed for Windows)');
    return 0;
  }
}
