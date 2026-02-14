import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glucopatch/core/constants/app_colors.dart';
import 'package:glucopatch/features/dashboard/data/repositories/glucose_repository.dart';
import 'package:glucopatch/features/settings/data/services/backup_service.dart';
import 'package:glucopatch/features/settings/presentation/providers/settings_provider.dart';
import 'package:glucopatch/shared/widgets/neumorphic_card.dart';

import 'package:glucopatch/features/settings/presentation/pages/hardware_status_screen.dart';
import 'package:glucopatch/features/reports/presentation/pages/report_screen.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    print("DEBUG: Settings AI Key: '${ref.watch(settingsProvider).aiApiKey}'");
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor:
          Colors.transparent, // Allow ThemeScaffold gradient to show
      appBar: AppBar(
        title: Text(
          'Settings',
          style: TextStyle(color: AppColors.getTextPrimary(isDark)),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: AppColors.getTextPrimary(isDark)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildSectionHeader('Device & Hardware', isDark),
          _buildNeumorphicTile(
            title: 'Hardware Status',
            subtitle: 'Ampule, Wick, Battery & Cost',
            icon: Icons.memory,
            isDark: isDark,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HardwareStatusScreen()),
              );
            },
          ),
          const SizedBox(height: 32),

          _buildSectionHeader('Preferences', isDark),
          _buildNeumorphicTile(
            title: 'Glucose Units',
            subtitle: 'mg/dL (USA)',
            trailing: Switch(value: true, onChanged: (val) {}), // Mock toggle
            isDark: isDark,
          ),
          const SizedBox(height: 16),
          _buildNeumorphicTile(
            title: 'Dark Mode',
            subtitle: isDark ? 'Cyber-Medical Active' : 'Light Mode',
            trailing: Switch(
              value: ref.watch(settingsProvider).isDarkMode,
              onChanged: (val) {
                ref.read(settingsProvider.notifier).toggleDarkMode(val);
              },
            ),
            isDark: isDark,
          ),

          const SizedBox(height: 32),
          _buildSectionHeader('Doctor\'s Portal', isDark),
          _buildNeumorphicTile(
            title: 'Share with Doctor',
            subtitle: 'Generate PDF Report',
            icon: Icons.assignment_ind,
            isDark: isDark,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ReportScreen()),
              );
            },
          ),
          const SizedBox(height: 32),
          _buildSectionHeader('AI Intelligence', isDark),
          _buildNeumorphicTile(
            title: 'AI Camera Key',
            subtitle: ref.watch(settingsProvider).aiApiKey != null
                ? 'Key Configured (Tap to Change)'
                : 'Not Set (Tap to Add)',
            icon: Icons.key,
            isDark: isDark,
            onTap: () => _showApiKeyDialog(context, ref),
          ),

          const SizedBox(height: 32),
          _buildSectionHeader('Data Management', isDark),
          _buildNeumorphicTile(
            title: 'Export Data',
            subtitle: 'Backup to JSON file',
            icon: Icons.upload_file,
            isDark: isDark,
            onTap: () async {
              final backupService = BackupService(GlucoseRepository());
              await backupService.exportData();
            },
          ),
          const SizedBox(height: 16),
          _buildNeumorphicTile(
            title: 'Cloud Sync',
            subtitle: 'Last synced: Never',
            icon: Icons.cloud_sync,
            isDark: isDark,
            onTap: () async {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Syncing to Cloud...')),
              );
              await Future.delayed(const Duration(seconds: 2));
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Sync Complete! (Mock)')),
                );
              }
            },
          ),
          const SizedBox(height: 16),
          _buildNeumorphicTile(
            title: 'Import Data',
            subtitle: 'Restore from JSON',
            icon: Icons.download,
            isDark: isDark,
            onTap: () async {
              final backupService = BackupService(GlucoseRepository());
              await backupService.importData();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Import functionality ready')),
              );
            },
          ),

          const SizedBox(height: 32),
          _buildSectionHeader('About', isDark),
          _buildNeumorphicTile(
            title: 'Version',
            subtitle: '3.0.0 (Build 101)',
            icon: Icons.info_outline,
            isDark: isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 4),
      child: Text(
        title,
        style: TextStyle(
          color: AppColors.getTextSecondary(isDark),
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _buildNeumorphicTile({
    required String title,
    String? subtitle,
    Widget? trailing,
    IconData? icon,
    VoidCallback? onTap,
    required bool isDark,
  }) {
    return NeumorphicCard(
      padding: EdgeInsets.zero,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: icon != null
            ? Icon(icon, color: AppColors.primaryAccent)
            : null,
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: AppColors.getTextPrimary(isDark),
          ),
        ),
        subtitle: subtitle != null
            ? Text(
                subtitle,
                style: TextStyle(color: AppColors.getTextSecondary(isDark)),
              )
            : null,
        trailing:
            trailing ??
            (onTap != null
                ? Icon(
                    Icons.chevron_right,
                    color: AppColors.getTextSecondary(isDark),
                  )
                : null),
        onTap: onTap,
      ),
    );
  }

  void _showApiKeyDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController(
      text: ref.read(settingsProvider).aiApiKey ?? '',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Enter AI API Key'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Enter your OpenAI API Key to enable advanced cloud-based calorie estimation.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'API Key',
                hintText: 'sk-...',
              ),
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(settingsProvider.notifier).setApiKey(controller.text);
              Navigator.pop(context);
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('API Key Saved!')));
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
