import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glucopatch/features/medication/data/repositories/medication_repository.dart';
import 'package:glucopatch/features/medication/domain/models/medication.dart';
import 'package:uuid/uuid.dart';

final medicationRepositoryProvider = Provider((ref) => MedicationRepository());

final medicationListProvider =
    NotifierProvider<MedicationListNotifier, List<Medication>>(
      MedicationListNotifier.new,
    );

class MedicationListNotifier extends Notifier<List<Medication>> {
  late final MedicationRepository _repository;

  @override
  List<Medication> build() {
    _repository = ref.read(medicationRepositoryProvider);
    loadMedications();
    return [];
  }

  Future<void> loadMedications() async {
    try {
      final meds = await _repository.getMedications();
      state = meds;
    } catch (e) {
      // Handle error
    }
  }

  Future<void> addMedication({
    required String name,
    required String dosage,
    required String unit,
    required int frequency,
    required List<String> times,
    required bool notify,
  }) async {
    final newMed = Medication(
      id: const Uuid().v4(),
      name: name,
      dosage: dosage,
      unit: unit,
      frequency: frequency,
      times: times,
      notify: notify,
    );

    await _repository.addMedication(newMed);
    state = [...state, newMed];
  }
}
