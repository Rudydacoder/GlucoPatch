import 'package:flutter/material.dart';
import 'package:glucopatch/core/constants/app_colors.dart';
import 'package:glucopatch/features/reports/data/services/report_generator_service.dart';
import 'package:glucopatch/shared/widgets/primary_button.dart';
import 'package:glucopatch/shared/widgets/neumorphic_card.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  int _selectedDays = 7;
  bool _isGenerating = false;
  final ReportGeneratorService _reportService = ReportGeneratorService();

  Future<void> _generateReport() async {
    setState(() => _isGenerating = true);

    try {
      // Mock Data for Report (would come from Repository in real app)
      final endDate = DateTime.now();
      final startDate = endDate.subtract(Duration(days: _selectedDays));

      // Simulating data fetching
      await Future.delayed(const Duration(seconds: 1));

      await _reportService.generateReport(
        userName: "Markus",
        patientId: "GP-2026-X892",
        startDate: startDate,
        endDate: endDate,
        avgGlucose: 132.0,
        tirPercent: 78.0,
        hyperEvents: 4,
        hypoEvents: 1,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Report generated successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error generating report: $e')));
      }
    } finally {
      if (mounted) setState(() => _isGenerating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Doctor\'s Share Portal',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const BackButton(color: AppColors.textPrimary),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Generate Clinical Report',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Select a time range to generate a PDF summary for your healthcare provider.',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 32),
            const Text(
              'Time Range',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _buildOptionChip(7, 'Last 7 Days'),
                const SizedBox(width: 12),
                _buildOptionChip(30, 'Last 30 Days'),
              ],
            ),
            const SizedBox(height: 32),
            const Text(
              'Included in Report:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 16),
            _buildFeatureList(),
            const Spacer(),
            PrimaryButton(
              text: _isGenerating ? 'Generating...' : 'Generate & Share PDF',
              icon: Icons.share,
              color: AppColors.primaryAccent,
              isLoading: _isGenerating,
              onPressed: _isGenerating ? () {} : _generateReport,
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionChip(int days, String label) {
    final isSelected = _selectedDays == days;
    return GestureDetector(
      onTap: () => setState(() => _selectedDays = days),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryAccent : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primaryAccent : Colors.grey.shade300,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primaryAccent.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureList() {
    return NeumorphicCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: const [
          _ReportFeatureItem(
            icon: Icons.show_chart,
            text: 'Glucose Trends Graph',
          ),
          Divider(),
          _ReportFeatureItem(
            icon: Icons.analytics,
            text: 'Time-in-Range Statistics',
          ),
          Divider(),
          _ReportFeatureItem(
            icon: Icons.restaurant,
            text: 'Meal Impact Analysis',
          ),
          Divider(),
          _ReportFeatureItem(
            icon: Icons.warning_amber,
            text: 'Hypo/Hyper Events Log',
          ),
        ],
      ),
    );
  }
}

class _ReportFeatureItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const _ReportFeatureItem({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primaryAccent, size: 20),
          const SizedBox(width: 12),
          Text(text, style: const TextStyle(fontWeight: FontWeight.w500)),
          const Spacer(),
          const Icon(Icons.check_circle, color: AppColors.success, size: 16),
        ],
      ),
    );
  }
}
