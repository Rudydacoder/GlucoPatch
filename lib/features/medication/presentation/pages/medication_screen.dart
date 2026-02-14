import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glucopatch/core/constants/app_colors.dart';
import 'package:glucopatch/features/medication/presentation/providers/medication_provider.dart';
import 'package:glucopatch/features/medication/presentation/pages/add_medication_screen.dart';
import 'package:glucopatch/shared/widgets/neumorphic_card.dart';

class MedicationScreen extends ConsumerWidget {
  const MedicationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final medications = ref.watch(medicationListProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackgroundCenter
          : AppColors.background,
      appBar: AppBar(
        title: Text(
          'Medication Tracking',
          style: TextStyle(color: AppColors.getTextPrimary(isDark)),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: AppColors.getTextPrimary(isDark)),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_active),
            onPressed: () => _simulateReminder(context),
            tooltip: 'Simulate Reminder',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildImpactAnalysis(isDark),
            const SizedBox(height: 24),
            Text(
              'Your Medications',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.getTextPrimary(isDark),
              ),
            ),
            const SizedBox(height: 16),
            if (medications.isEmpty)
              Center(
                child: Padding(
                  padding: EdgeInsets.all(32.0),
                  child: Text(
                    'No medications added yet.',
                    style: TextStyle(color: AppColors.getTextSecondary(isDark)),
                  ),
                ),
              )
            else
              ...medications
                  .map((med) => _buildMedicationCard(med, isDark))
                  .toList(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddMedicationScreen(),
            ),
          );
        },
        backgroundColor: AppColors.primaryAccent,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildImpactAnalysis(bool isDark) {
    return NeumorphicCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '📊 Metformin Impact',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.getTextPrimary(isDark),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Logged: 26/28 doses (93%)',
            style: TextStyle(color: AppColors.getTextSecondary(isDark)),
          ),
          const SizedBox(height: 16),
          _buildStatRow(
            'With medication:',
            '132 mg/dL avg',
            AppColors.success,
            isDark,
          ),
          _buildStatRow(
            'Missed doses:',
            '156 mg/dL avg',
            AppColors.warning,
            isDark,
          ),
          const Divider(height: 24),
          Text(
            '💡 Insight:',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.getTextPrimary(isDark),
            ),
          ),
          Text(
            'Consistent timing gives better results than variable timing.',
            style: TextStyle(
              fontStyle: FontStyle.italic,
              color: AppColors.getTextSecondary(isDark),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value, Color color, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(color: AppColors.getTextPrimary(isDark)),
          ),
          Text(
            value,
            style: TextStyle(fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }

  Widget _buildMedicationCard(med, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: NeumorphicCard(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primaryAccent.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.medication,
                color: AppColors.primaryAccent,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    med.name,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: AppColors.getTextPrimary(isDark),
                    ),
                  ),
                  Text(
                    '${med.dosage} ${med.unit} • ${med.frequency == 1 ? "Once" : "Twice"} Daily',
                    style: TextStyle(
                      color: AppColors.getTextSecondary(isDark),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: (med.times as List<String>)
                  .map(
                    (t) => Text(
                      t,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryAccent,
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }

  void _simulateReminder(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.notifications_active, color: AppColors.primaryAccent),
            SizedBox(width: 8),
            Text('Medication Reminder'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Metformin 500mg - 8:00 AM',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            SizedBox(height: 8),
            Text('It\'s time to take your medication.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Snooze'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryAccent,
            ),
            child: const Text('Take Now'),
          ),
        ],
      ),
    );
  }
}
