import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vibration/vibration.dart';
import 'package:glucopatch/features/scan/domain/models/scan_state.dart';
import 'package:glucopatch/features/dashboard/domain/models/glucose_reading.dart';
import 'package:glucopatch/features/dashboard/presentation/providers/glucose_provider.dart';
import 'package:glucopatch/features/environment/data/services/weather_service.dart';
import 'package:glucopatch/features/environment/domain/models/weather_data.dart';

final scanProvider = NotifierProvider<ScanNotifier, ScanState>(
  ScanNotifier.new,
);

class ScanNotifier extends Notifier<ScanState> {
  Timer? _timer;

  @override
  ScanState build() {
    return const ScanState();
  }

  Future<void> startScan() async {
    if (state.phase != ScanPhase.idle && state.phase != ScanPhase.completed) {
      return;
    }

    // Phase 1: Bioimpedance (1s)
    await _runPhase(ScanPhase.bioimpedance, 1, 'Checking Skin Contact...');

    // Phase 2: Sweat Induction (2s)
    await _runPhase(ScanPhase.sweatInduction, 2, 'Inducing Sweat (0.5mA)...');

    // Phase 3: Collection (2s)
    await _runPhase(ScanPhase.collection, 2, 'Collecting Sample...');

    // Phase 4: Reaction (2s)
    await _runPhase(ScanPhase.reaction, 2, 'Analyzing Enzymes...');

    // Phase 5: Processing (2s)
    await _runPhase(ScanPhase.processing, 2, 'Processing Signal...');

    // Phase 6: Calibration (1s)
    await _runPhase(
      ScanPhase.calibration,
      1,
      'Calibrating with Weather Data...',
    );

    // Weather Fetch & Correction
    final weatherService = WeatherService();
    double envCorrection = 0.0;
    double? temp;
    double? humidity;

    try {
      final weather = await weatherService.getCurrentWeather(
        0,
        0,
      ); // Mock coords
      temp = weather.temperature;
      humidity = weather.humidity;

      state = state.copyWith(
        statusMessage: 'Calibrated: ${temp}°C, ${humidity}%',
      );
    } catch (_) {
      // Ignore errors for simulation
    }

    // Calculate mock result with slight random variation
    final baseValue = 110.0 + (DateTime.now().second % 20) - 10;

    if (temp != null && humidity != null) {
      final dummyWeather = WeatherData(temperature: temp, humidity: humidity);
      envCorrection =
          weatherService.applyEnvironmentalCorrection(baseValue, dummyWeather) -
          baseValue;
    }

    final finalValue = baseValue + envCorrection;

    // Save to DB
    final repository = ref.read(glucoseRepositoryProvider);
    await repository.addReading(finalValue, GlucoseTrend.stable);

    // Generate detailed results
    final rawSignal = (baseValue * 1.8) + 15.0; // Mock raw signal in uA

    final insight = finalValue > 140
        ? "Elevated reading 2h after lunch.\nProbable cause: High carb meal (est. 78g)"
        : "Stable glucose levels within target range.";
    final recommendation = finalValue > 140
        ? "Take a 15-min walk to reduce spike by ~25 mg/dL"
        : "Keep up the good work!";

    // Complete
    state = state.copyWith(
      phase: ScanPhase.completed,
      statusMessage: 'Scan Complete',
      progress: 1.0,
      timeRemaining: 0,
      resultValue: finalValue,
      rawSignal: rawSignal,
      calibrationCorrection: -2.0, // Mock baseline correction
      environmentalCorrection: envCorrection,
      weatherTemperature: temp,
      weatherHumidity: humidity,
      smartDetectiveInsight: insight,
      recommendation: recommendation,
    );

    // Haptic Feedback for completion
    if (await Vibration.hasVibrator() == true) {
      Vibration.vibrate(duration: 500);
    }
  }

  Future<void> _runPhase(ScanPhase phase, int duration, String message) async {
    state = state.copyWith(
      phase: phase,
      timeRemaining: duration,
      progress: 0.0,
      statusMessage: message,
    );

    final completer = Completer<void>();
    int remaining = duration;

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      remaining--;
      double progress = 1.0 - (remaining / duration);

      if (remaining <= 0) {
        timer.cancel();
        // In Notifier, we can access state directly.
        // Need to check if mounted/active if logic gets complex, but for now safe.
        // Update state to finished for this phase
        state = state.copyWith(timeRemaining: 0, progress: 1.0);
        completer.complete();
      } else {
        state = state.copyWith(timeRemaining: remaining, progress: progress);
      }
    });

    await completer.future;

    // Haptic Feedback per phase
    if (await Vibration.hasVibrator() == true) {
      Vibration.vibrate(duration: 100);
    }
  }

  void reset() {
    _timer?.cancel();
    state = const ScanState();
  }
}
