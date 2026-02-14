import 'package:flutter/material.dart';
import 'package:glucopatch/core/constants/app_colors.dart';
import 'package:glucopatch/features/dashboard/data/services/meal_analyzer_service.dart';
import 'package:glucopatch/features/dashboard/data/services/image_recognition_service.dart';
import 'package:glucopatch/shared/widgets/primary_button.dart';
import 'package:glucopatch/shared/widgets/neumorphic_card.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class MealEntryScreen extends StatefulWidget {
  const MealEntryScreen({super.key});

  @override
  State<MealEntryScreen> createState() => _MealEntryScreenState();
}

class _MealEntryScreenState extends State<MealEntryScreen> {
  final MealAnalyzerService _analyzer = MealAnalyzerService();
  final ImageRecognitionService _imageRecognition = ImageRecognitionService();
  final TextEditingController _searchController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  List<Map<String, dynamic>> _searchResults = [];
  File? _selectedImage;
  double _portionMultiplier = 1.0; // 0.5 = Small, 1.0 = Medium, 1.5 = Large
  bool _isAnalyzing = false;
  List<String> _detectedFoods = [];

  @override
  void initState() {
    super.initState();
    _initializeImageRecognition();
  }

  Future<void> _initializeImageRecognition() async {
    await _imageRecognition.initialize();
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchResults = _analyzer.searchFood(query);
    });
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
        _isAnalyzing = true;
        _detectedFoods = [];
      });

      // Run image recognition
      try {
        final detectedFoods = await _imageRecognition.recognizeFood(
          File(image.path),
        );
        setState(() {
          _detectedFoods = detectedFoods;
          _isAnalyzing = false;

          // Auto-populate search if food detected
          if (detectedFoods.isNotEmpty) {
            _searchController.text = detectedFoods.first;
            _onSearchChanged(detectedFoods.first);
          }
        });
      } catch (e) {
        setState(() {
          _isAnalyzing = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Image analysis failed: $e')));
        }
      }
    }
  }

  void _selectFood(String foodName) {
    final result = _analyzer.analyzeFood(
      foodName,
      portionMultiplier: _portionMultiplier,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MealResultScreen(
          imageFile: _selectedImage,
          result: result,
          foodName: foodName,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackgroundCenter
          : AppColors.background,
      appBar: AppBar(
        title: Text(
          'Log Meal',
          style: TextStyle(color: AppColors.getTextPrimary(isDark)),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: AppColors.getTextPrimary(isDark)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Optional Photo
            if (_selectedImage != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.file(
                  _selectedImage!,
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              )
            else
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 150,
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.black.withOpacity(0.3)
                        : Colors.grey[200],
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withOpacity(0.1)
                          : Colors.grey[300]!,
                      style: BorderStyle.solid,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.camera_alt,
                        size: 48,
                        color: AppColors.getTextSecondary(isDark),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tap to add photo (optional)',
                        style: TextStyle(
                          color: AppColors.getTextSecondary(isDark),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 24),

            // AI Detected Foods (if any)
            if (_detectedFoods.isNotEmpty) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.primaryAccent.withOpacity(0.1)
                      : AppColors.primaryAccent.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.primaryAccent.withOpacity(
                      isDark ? 0.3 : 0.2,
                    ),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.auto_awesome,
                          color: AppColors.primaryAccent,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '🤖 AI Detected:',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: _detectedFoods
                          .map(
                            (food) => Chip(
                              label: Text(
                                food.replaceAll('_', ' ').toUpperCase(),
                              ),
                              backgroundColor: AppColors.primaryAccent
                                  .withOpacity(0.2),
                              onDeleted: () {
                                setState(() {
                                  _detectedFoods.remove(food);
                                });
                              },
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Analyzing indicator
            if (_isAnalyzing) ...[
              const LinearProgressIndicator(),
              const SizedBox(height: 8),
              Text(
                '🤖 Analyzing image...',
                style: TextStyle(
                  color: AppColors.primaryAccent,
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
            ],

            // Search Box
            Text(
              'What did you eat?',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.getTextPrimary(isDark),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              style: TextStyle(color: AppColors.getTextPrimary(isDark)),
              decoration: InputDecoration(
                hintText: 'Search food (e.g., biryani, pizza, apple)',
                hintStyle: TextStyle(color: AppColors.getTextSecondary(isDark)),
                prefixIcon: Icon(
                  Icons.search,
                  color: AppColors.getTextSecondary(isDark),
                ),
                filled: true,
                fillColor: isDark
                    ? Colors.black.withOpacity(0.3)
                    : Colors.grey[100],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Portion Size Slider
            Text(
              'Portion Size',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.getTextPrimary(isDark),
              ),
            ),
            Row(
              children: [
                Text(
                  'Small',
                  style: TextStyle(color: AppColors.getTextSecondary(isDark)),
                ),
                Expanded(
                  child: Slider(
                    value: _portionMultiplier,
                    min: 0.5,
                    max: 1.5,
                    divisions: 2,
                    label: _portionMultiplier == 0.5
                        ? 'Small'
                        : _portionMultiplier == 1.0
                        ? 'Medium'
                        : 'Large',
                    onChanged: (value) {
                      setState(() {
                        _portionMultiplier = value;
                      });
                    },
                  ),
                ),
                Text(
                  'Large',
                  style: TextStyle(color: AppColors.getTextSecondary(isDark)),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Search Results
            Expanded(
              child: _searchResults.isEmpty
                  ? Center(
                      child: Text(
                        _searchController.text.isEmpty
                            ? 'Start typing to search foods'
                            : 'No foods found',
                        style: TextStyle(
                          color: AppColors.getTextSecondary(isDark),
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _searchResults.length,
                      itemBuilder: (context, index) {
                        final food = _searchResults[index];
                        return Card(
                          color: isDark
                              ? Colors.black.withOpacity(0.3)
                              : Colors.white,
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: const Icon(
                              Icons.restaurant,
                              color: AppColors.primaryAccent,
                            ),
                            title: Text(
                              food['name']
                                  .toString()
                                  .replaceAll('_', ' ')
                                  .toUpperCase(),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.getTextPrimary(isDark),
                              ),
                            ),
                            subtitle: Text(
                              '${food['carbs']}g carbs • ${food['protein']}g protein • ${food['calories']} kcal',
                              style: TextStyle(
                                color: AppColors.getTextSecondary(isDark),
                              ),
                            ),
                            trailing: Icon(
                              Icons.arrow_forward_ios,
                              size: 16,
                              color: AppColors.getTextSecondary(isDark),
                            ),
                            onTap: () => _selectFood(food['name']),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class MealResultScreen extends StatelessWidget {
  final File? imageFile;
  final MealAnalysisResult result;
  final String foodName;

  const MealResultScreen({
    super.key,
    this.imageFile,
    required this.result,
    required this.foodName,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(
          'Meal Analysis',
          style: TextStyle(color: AppColors.getTextPrimary(isDark)),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: AppColors.getTextPrimary(isDark)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Meal Photo (if available)
          if (imageFile != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.file(
                imageFile!,
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
          if (imageFile != null) const SizedBox(height: 24),

          // Food Name
          NeumorphicCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "🍽️ Food:",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppColors.getTextPrimary(isDark),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  foodName.replaceAll('_', ' ').toUpperCase(),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryAccent,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Nutritional Breakdown
          NeumorphicCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "📊 Nutritional Breakdown:",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppColors.getTextPrimary(isDark),
                  ),
                ),
                const SizedBox(height: 12),
                _buildMacroBar(
                  "Carbs",
                  "${result.carbs.toInt()}g",
                  result.carbs / 100,
                  Colors.orange,
                  isDark,
                ),
                _buildMacroBar(
                  "Protein",
                  "${result.protein.toInt()}g",
                  result.protein / 100,
                  AppColors.primaryAccent,
                  isDark,
                ),
                _buildMacroBar(
                  "Fat",
                  "${result.fat.toInt()}g",
                  result.fat / 100,
                  Colors.redAccent,
                  isDark,
                ),
                const SizedBox(height: 8),
                Text(
                  "Calories: ${result.calories.toInt()} kcal",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: AppColors.getTextPrimary(isDark),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Glycemic Impact
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: result.glycemicScore > 7
                  ? Colors.red.shade50.withOpacity(isDark ? 0.2 : 1.0)
                  : Colors.green.shade50.withOpacity(isDark ? 0.2 : 1.0),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: result.glycemicScore > 7
                    ? Colors.red.shade200
                    : Colors.green.shade200,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "🎯 Glycemic Impact Score",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    Text(
                      "${result.glycemicScore.toStringAsFixed(1)}/10",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: result.glycemicScore > 7
                            ? Colors.red
                            : Colors.green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  result.glycemicScore > 7
                      ? "⚠️ High carb load - expect spike"
                      : "✅ Moderate impact",
                  style: TextStyle(
                    color: result.glycemicScore > 7
                        ? Colors.red.shade700
                        : Colors.green.shade700,
                  ),
                ),
                const Divider(),
                Text(
                  "📈 Predicted Glucose Impact:",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                Text(
                  "Peak: ${result.predictedSpike}",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Actions
          PrimaryButton(
            text: "Save to Log",
            onPressed: () {
              Navigator.popUntil(context, (route) => route.isFirst);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Meal logged successfully!')),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildMacroBar(
    String label,
    String value,
    double pct,
    Color color,
    bool isDark,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 60,
            child: Text(
              label,
              style: TextStyle(color: AppColors.getTextSecondary(isDark)),
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                Container(
                  height: 10,
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.black.withOpacity(0.2)
                        : Colors.grey[200],
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: pct.clamp(0.0, 1.0),
                  child: Container(
                    height: 10,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 40,
            child: Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.getTextPrimary(isDark),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
