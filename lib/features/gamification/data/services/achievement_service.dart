import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final achievementProvider =
    AsyncNotifierProvider<AchievementNotifier, List<Achievement>>(() {
      return AchievementNotifier();
    });

class Achievement {
  final String id;
  final String title;
  final String description;
  final bool isUnlocked;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    this.isUnlocked = false,
  });

  Achievement copyWith({bool? isUnlocked}) {
    return Achievement(
      id: id,
      title: title,
      description: description,
      isUnlocked: isUnlocked ?? this.isUnlocked,
    );
  }
}

class AchievementNotifier extends AsyncNotifier<List<Achievement>> {
  static const _keyUnlocked = 'achievements_unlocked';

  final List<Achievement> _baseAchievements = [
    Achievement(
      id: 'start',
      title: 'First Step',
      description: 'Complete your first scan.',
    ),
    Achievement(
      id: 'streak_3',
      title: 'Consistency',
      description: 'Scan 3 days in a row.',
    ),
    Achievement(
      id: 'meta_90',
      title: 'Metabolic Master',
      description: 'Achieve a Metabolic Score of 90+.',
    ),
  ];

  @override
  Future<List<Achievement>> build() async {
    return _loadAchievements();
  }

  Future<List<Achievement>> _loadAchievements() async {
    final prefs = await SharedPreferences.getInstance();
    final unlockedIds = prefs.getStringList(_keyUnlocked) ?? [];

    return _baseAchievements.map((a) {
      return a.copyWith(isUnlocked: unlockedIds.contains(a.id));
    }).toList();
  }

  Future<void> unlock(String id) async {
    final currentState = state.value ?? [];
    if (currentState.any((a) => a.id == id && !a.isUnlocked)) {
      final newState = currentState.map((a) {
        return a.id == id ? a.copyWith(isUnlocked: true) : a;
      }).toList();

      state = AsyncData(newState);
      await _saveState(newState);
    }
  }

  Future<void> _saveState(List<Achievement> achievements) async {
    final prefs = await SharedPreferences.getInstance();
    final unlockedIds = achievements
        .where((a) => a.isUnlocked)
        .map((a) => a.id)
        .toList();
    await prefs.setStringList(_keyUnlocked, unlockedIds);
  }
}
