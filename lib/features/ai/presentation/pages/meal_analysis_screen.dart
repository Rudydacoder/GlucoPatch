import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:glucopatch/core/constants/app_colors.dart';
import 'package:glucopatch/core/constants/api_keys.dart';
import 'package:glucopatch/features/ai/data/services/meal_service.dart';
import 'package:glucopatch/features/settings/presentation/providers/settings_provider.dart';
import 'package:glucopatch/shared/widgets/neumorphic_card.dart';

class MealAnalysisScreen extends ConsumerStatefulWidget {
  const MealAnalysisScreen({super.key});

  @override
  ConsumerState<MealAnalysisScreen> createState() => _MealAnalysisScreenState();
}

class _MealAnalysisScreenState extends ConsumerState<MealAnalysisScreen> {
  File? _image;
  String? _result;
  bool _isAnalyzing = false;
  final MealService _mealService = MealService();

  Future<void> _pickImage(ImageSource source) async {
    final apiKey = ref.read(settingsProvider).aiApiKey;

    // Pick Image
    final pickedPath = await _mealService.pickImage(source);

    if (pickedPath != null) {
      setState(() {
        _image = File(pickedPath);
        _result = null;
        _isAnalyzing = true;
      });

      // Analyze
      final result = await _mealService.analyzeFood(pickedPath, apiKey: apiKey);

      if (mounted) {
        setState(() {
          _result = result;
          _isAnalyzing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsKey = ref.watch(settingsProvider).aiApiKey;
    final isCloudEnabled =
        (settingsKey != null && settingsKey.isNotEmpty) ||
        (ApiKeys.openAiApiKey != 'YOUR_OPENAI_API_KEY');

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('AI Meal Analyzer'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          if (isCloudEnabled)
            const Padding(
              padding: EdgeInsets.only(right: 16.0),
              child: Icon(Icons.cloud_done, color: Colors.green),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            NeumorphicCard(
              height: 300,
              child: _image != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(_image!, fit: BoxFit.cover),
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.camera_alt,
                          size: 64,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          isCloudEnabled
                              ? 'Take a photo for AI Analysis'
                              : 'Take a photo (On-Device Mode)',
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ElevatedButton.icon(
                              onPressed: () => _pickImage(ImageSource.camera),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primaryAccent,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                              ),
                              icon: const Icon(Icons.camera_alt),
                              label: const Text('Camera'),
                            ),
                            const SizedBox(width: 16),
                            OutlinedButton.icon(
                              onPressed: () => _pickImage(ImageSource.gallery),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.primaryAccent,
                                side: const BorderSide(
                                  color: AppColors.primaryAccent,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                              ),
                              icon: const Icon(Icons.photo_library),
                              label: const Text('Gallery'),
                            ),
                          ],
                        ),
                      ],
                    ),
            ),
            const SizedBox(height: 32),
            if (_isAnalyzing)
              Column(
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    isCloudEnabled
                        ? 'Consulting Cloud AI...'
                        : 'Analyzing on Device...',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              )
            else if (_result != null)
              NeumorphicCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Text(
                      'Analysis Result',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _result!,
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.textPrimary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (!isCloudEnabled) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.amber.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.amber),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.warning_amber,
                              size: 16,
                              color: Colors.amber,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Cloud AI is disabled (No API Key)',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.amber,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    // Mock Nutrients (In real app, parse from AI response)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _NutrientBadge(
                          label: 'Carbs',
                          value: _extractValue(_result!, 'Carbs') ?? '?',
                          color: Colors.orange,
                        ),
                        const _NutrientBadge(
                          label: 'Protein',
                          value:
                              '?', // AI prompt didn't ask for protein specifically yet
                          color: Colors.green,
                        ),
                        const _NutrientBadge(
                          label: 'Fat',
                          value: '?',
                          color: Colors.red,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  String? _extractValue(String text, String key) {
    // Simple regex to find "15g Carbs" or similar
    // This is brittle but works for the demo prompt format
    final RegExp regex = RegExp(r'(\d+)g\s+' + key);
    final match = regex.firstMatch(text);
    if (match != null) {
      return '${match.group(1)}g';
    }
    return null;
  }
}

class _NutrientBadge extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _NutrientBadge({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Text(
            value,
            style: TextStyle(fontWeight: FontWeight.bold, color: color),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
