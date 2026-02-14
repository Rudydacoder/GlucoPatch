import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glucopatch/features/gamification/data/models/gamification_models.dart';

// --- State ---
class GamificationState {
  final UserDailyData dailyData;
  final int healthScore;
  final List<Achievement> achievements;

  const GamificationState({
    required this.dailyData,
    required this.healthScore,
    required this.achievements,
  });

  GamificationState copyWith({
    UserDailyData? dailyData,
    int? healthScore,
    List<Achievement>? achievements,
  }) {
    return GamificationState(
      dailyData: dailyData ?? this.dailyData,
      healthScore: healthScore ?? this.healthScore,
      achievements: achievements ?? this.achievements,
    );
  }
}

// --- Notifier ---
class GamificationNotifier extends Notifier<GamificationState> {
  @override
  GamificationState build() {
    // Initial State with Mock Data
    final initialData = UserDailyData.mock();
    final initialAchievements = _getInitialAchievements();

    return GamificationState(
      dailyData: initialData,
      healthScore: _calculateHealthScore(initialData),
      achievements: initialAchievements,
    );
  }

  void refreshData() {
    // In a real app, fetch from DB. Here we just recalculate.
    final newData = UserDailyData.mock();
    // Maybe verify achievements
    _checkAchievements(newData);

    state = state.copyWith(
      dailyData: newData,
      healthScore: _calculateHealthScore(newData),
    );
  }

  int _calculateHealthScore(UserDailyData data) {
    int score = 1000; // Base score

    // Time in Range (+/- 2 per % above/below 70%)
    score += ((data.tirPercent - 70) * 2).toInt();

    // Test Adherence
    if (data.testsToday >= 4) {
      score += 50;
    } else {
      score -= 20 * (4 - data.testsToday);
    }

    // Meal Logging
    score += data.mealsLogged * 10;

    // Spike Events (penalize)
    score -= data.spikesOver50 * 15;

    // Exercise (max +50 for 150 min)
    score += min(data.exerciseMinutes ~/ 3, 50);

    // Medication Adherence
    if (data.missedMeds > 0) score -= 25 * data.missedMeds;

    return max(0, score);
  }

  void _checkAchievements(UserDailyData data) {
    List<Achievement> updatedList = List.from(state.achievements);
    bool changed = false;

    // 1. Week Warrior (Streak)
    for (int i = 0; i < updatedList.length; i++) {
      if (updatedList[i].id == '3day_streak' && !updatedList[i].isUnlocked) {
        if (data.streakDays >= 7) {
          updatedList[i] = updatedList[i].copyWith(unlockedAt: DateTime.now());
          changed = true;
        } else {
          // Update progress
          updatedList[i] = updatedList[i].copyWith(
            progress: data.streakDays / 7.0,
            currentStep: data.streakDays,
          );
          changed = true;
        }
      }

      // 2. Meal Master
      if (updatedList[i].id == 'meal_master') {
        // Mock total meals for demo
        int totalMealsMock = 24;
        if (totalMealsMock >= 100 && !updatedList[i].isUnlocked) {
          updatedList[i] = updatedList[i].copyWith(unlockedAt: DateTime.now());
          changed = true;
        } else {
          updatedList[i] = updatedList[i].copyWith(
            progress: totalMealsMock / 100.0,
            currentStep: totalMealsMock,
          );
          changed = true;
        }
      }
    }

    if (changed) {
      state = state.copyWith(achievements: updatedList);
    }
  }

  List<Achievement> _getInitialAchievements() {
    return [
      const Achievement(
        id: '3day_streak',
        name: 'Week Warrior',
        description: '7-day testing streak',
        icon: '🔥',
        totalSteps: 7,
      ),
      Achievement(
        id: 'early_bird',
        name: 'Early Bird',
        description: 'Test before 8 AM for 3 days',
        icon: '🌅',
        unlockedAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      const Achievement(
        id: 'meal_master',
        name: 'Meal Master',
        description: 'Log 100 meals',
        icon: '🍽️',
        totalSteps: 100,
        currentStep: 24,
        progress: 0.24,
      ),
      Achievement(
        id: 'tir_gold',
        name: 'Gold Range',
        description: '90% TIR for 24 hours',
        icon: '🏆',
        unlockedAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
      const Achievement(
        id: 'sleep_champ',
        name: 'Sleep Champion',
        description: 'Stable glucose overnight (7 days)',
        icon: '💤',
        totalSteps: 7,
        currentStep: 4,
        progress: 0.57, // 4/7
      ),
    ];
  }
}

final gamificationProvider =
    NotifierProvider<GamificationNotifier, GamificationState>(
      GamificationNotifier.new,
    );
