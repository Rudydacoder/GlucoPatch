import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glucopatch/core/constants/app_colors.dart';
import 'package:glucopatch/features/medication/presentation/providers/medication_provider.dart';
import 'package:glucopatch/shared/widgets/neumorphic_card.dart';

class AddMedicationScreen extends ConsumerStatefulWidget {
  const AddMedicationScreen({super.key});

  @override
  ConsumerState<AddMedicationScreen> createState() =>
      _AddMedicationScreenState();
}

class _AddMedicationScreenState extends ConsumerState<AddMedicationScreen> {
  final _nameController = TextEditingController();
  final _dosageController = TextEditingController();
  String _unit = 'mg';
  int _frequency = 1; // 1 = Once, 2 = Twice
  List<TimeOfDay> _times = [
    const TimeOfDay(hour: 8, minute: 0),
  ]; // Default 8 AM
  bool _notify = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Add Medication'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSearchInput(),
            const SizedBox(height: 24),
            _buildCommonMeds(),
            const SizedBox(height: 24),
            Text(
              'Details',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            NeumorphicCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Medication Name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: _dosageController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Dosage',
                            border: OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 1,
                        child: DropdownButtonFormField<String>(
                          value: _unit,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 10,
                            ),
                          ),
                          items: ['mg', 'ml', 'pills', 'IU'].map((u) {
                            return DropdownMenuItem(value: u, child: Text(u));
                          }).toList(),
                          onChanged: (v) => setState(() => _unit = v!),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Schedule',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            NeumorphicCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Frequency'),
                  Row(
                    children: [
                      Radio<int>(
                        value: 1,
                        groupValue: _frequency,
                        onChanged: (v) {
                          setState(() {
                            _frequency = v!;
                            // Adjust times list size
                            if (_times.length > 1) _times = [_times.first];
                          });
                        },
                      ),
                      const Text('Once Daily'),
                      const SizedBox(width: 20),
                      Radio<int>(
                        value: 2,
                        groupValue: _frequency,
                        onChanged: (v) {
                          setState(() {
                            _frequency = v!;
                            if (_times.length < 2) {
                              _times.add(const TimeOfDay(hour: 20, minute: 0));
                            }
                          });
                        },
                      ),
                      const Text('Twice Daily'),
                    ],
                  ),
                  const Divider(),
                  const Text('Times'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: _times.asMap().entries.map((entry) {
                      final index = entry.key;
                      final time = entry.value;
                      return ActionChip(
                        avatar: const Icon(Icons.access_time, size: 16),
                        label: Text(time.format(context)),
                        onPressed: () async {
                          final newTime = await showTimePicker(
                            context: context,
                            initialTime: time,
                          );
                          if (newTime != null) {
                            setState(() {
                              _times[index] = newTime;
                            });
                          }
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Checkbox(
                        value: _notify,
                        onChanged: (v) => setState(() => _notify = v!),
                      ),
                      const Text('Notify 30 min before'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _saveMedication,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Save Medication'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchInput() {
    return TextField(
      decoration: InputDecoration(
        hintText: 'Search medication...',
        prefixIcon: const Icon(Icons.search),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildCommonMeds() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Common',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            _medChip('Metformin 500mg'),
            _medChip('Insulin Glargine'),
            _medChip('Glimepiride 2mg'),
          ],
        ),
      ],
    );
  }

  Widget _medChip(String label) {
    return ActionChip(
      label: Text(label),
      backgroundColor: AppColors.primaryAccent.withOpacity(0.1),
      labelStyle: const TextStyle(color: AppColors.primaryAccent),
      onPressed: () {
        // Auto-fill logic mock
        final parts = label.split(' ');
        _nameController.text = parts[0];
        if (parts.length > 1 && parts[1].contains('mg')) {
          _dosageController.text = parts[1].replaceAll('mg', '');
          setState(() => _unit = 'mg');
        }
      },
    );
  }

  void _saveMedication() {
    if (_nameController.text.isEmpty) return;

    final timesStrings = _times.map((t) => '${t.hour}:${t.minute}').toList();

    ref
        .read(medicationListProvider.notifier)
        .addMedication(
          name: _nameController.text,
          dosage: _dosageController.text,
          unit: _unit,
          frequency: _frequency,
          times: timesStrings,
          notify: _notify,
        );

    Navigator.pop(context);
  }
}
