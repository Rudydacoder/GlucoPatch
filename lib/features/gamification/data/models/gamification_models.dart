class UserDailyData {
  final double tirPercent;
  final int testsToday;
  final int mealsLogged;
  final int spikesOver50;
  final int exerciseMinutes;
  final int missedMeds;
  final int streakDays;

  const UserDailyData({
    required this.tirPercent,
    required this.testsToday,
    required this.mealsLogged,
    required this.spikesOver50,
    required this.exerciseMinutes,
    required this.missedMeds,
    required this.streakDays,
  });

  // Factory for mocking data
  factory UserDailyData.mock() {
    return const UserDailyData(
      tirPercent: 82.0,
      testsToday: 4,
      mealsLogged: 3,
      spikesOver50: 1,
      exerciseMinutes: 45,
      missedMeds: 0,
      streakDays: 7,
    );
  }
}

class Achievement {
  final String id;
  final String name;
  final String description;
  final String icon;
  final DateTime? unlockedAt;
  final double progress; // 0.0 to 1.0 (some badges have progress bars)
  final int currentStep;
  final int totalSteps;

  const Achievement({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    this.unlockedAt,
    this.progress = 0.0,
    this.currentStep = 0,
    this.totalSteps = 1,
  });

  bool get isUnlocked => unlockedAt != null;

  Achievement copyWith({
    DateTime? unlockedAt,
    double? progress,
    int? currentStep,
  }) {
    return Achievement(
      id: id,
      name: name,
      description: description,
      icon: icon,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      progress: progress ?? this.progress,
      currentStep: currentStep ?? this.currentStep,
      totalSteps: totalSteps,
    );
  }
}
