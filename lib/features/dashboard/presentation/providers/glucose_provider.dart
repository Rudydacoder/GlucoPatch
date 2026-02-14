import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glucopatch/features/dashboard/data/repositories/glucose_repository.dart';
import 'package:glucopatch/features/dashboard/domain/models/glucose_reading.dart';

final glucoseRepositoryProvider = Provider<GlucoseRepository>((ref) {
  return GlucoseRepository();
});

final latestReadingProvider = StreamProvider<GlucoseReading?>((ref) {
  final repository = ref.watch(glucoseRepositoryProvider);

  // Create a stream that emits the latest reading every 10 seconds or when updated
  // For now, simpler polling mechanism
  return Stream.periodic(const Duration(seconds: 5), (_) async {
    return await repository.getLatestReading();
  }).asyncMap((event) => event);
});

// Provider for chart data
final glucoseHistoryProvider = FutureProvider<List<GlucoseReading>>((
  ref,
) async {
  final repository = ref.watch(glucoseRepositoryProvider);
  final end = DateTime.now();
  final start = end.subtract(const Duration(hours: 24));
  return await repository.getReadings(start, end);
});
