import 'package:glucopatch/data/food_database.dart';

class MealAnalysisResult {
  final List<String> detectedFoods;
  final double carbs;
  final double protein;
  final double fat;
  final double calories;
  final double glycemicScore;
  final String predictedSpike;

  MealAnalysisResult({
    required this.detectedFoods,
    required this.carbs,
    required this.protein,
    required this.fat,
    required this.calories,
    required this.glycemicScore,
    required this.predictedSpike,
  });
}

class MealAnalyzerService {
  // Offline Search
  List<Map<String, dynamic>> searchFood(String query) {
    if (query.isEmpty) return [];

    final lowerQuery = query.toLowerCase();

    List<Map<String, dynamic>> results = [];

    FoodDatabase.foods.forEach((key, value) {
      if (key.contains(lowerQuery)) {
        results.add({'name': key, ...value});
      }
    });

    return results;
  }

  // Get details for specific food
  MealAnalysisResult analyzeFood(
    String foodName, {
    double portionMultiplier = 1.0,
  }) {
    final nutrition = FoodDatabase.findFood(foodName);

    if (nutrition == null) {
      // Return zeroes if not found
      return MealAnalysisResult(
        detectedFoods: [foodName],
        carbs: 0,
        protein: 0,
        fat: 0,
        calories: 0,
        glycemicScore: 0,
        predictedSpike: "Unknown",
      );
    }

    final carbs = (nutrition['carbs'] as num).toDouble() * portionMultiplier;
    final protein =
        (nutrition['protein'] as num).toDouble() * portionMultiplier;
    final fat = (nutrition['fat'] as num).toDouble() * portionMultiplier;
    final calories =
        (nutrition['calories'] as num).toDouble() * portionMultiplier;

    final scaledNutrition = {
      'carbs': carbs,
      'protein': protein,
      'fat': fat,
      'calories': calories,
    };

    return MealAnalysisResult(
      detectedFoods: [foodName],
      carbs: carbs,
      protein: protein,
      fat: fat,
      calories: calories,
      glycemicScore: FoodDatabase.calculateGlycemicScore(scaledNutrition),
      predictedSpike:
          "+${FoodDatabase.predictSpike(scaledNutrition).toInt()} mg/dL",
    );
  }

  // Legacy method signature support (optional, or can be removed if UI is updated)
  // For now, we'll keep a mock implementation that matches the old signature to avoid breaking callers instantly,
  // but the UI update step should switch to use searchFood/analyzeFood.
  // Actually, I'll update the UI too, so I can change this API freely.
}
