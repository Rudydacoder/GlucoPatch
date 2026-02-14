class Achievement {
  final String id;
  final String userId;
  final String achievementType;
  final DateTime unlockedAt;

  Achievement({
    required this.id,
    required this.userId,
    required this.achievementType,
    required this.unlockedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'achievement_type': achievementType,
      'unlocked_at': unlockedAt.millisecondsSinceEpoch,
    };
  }

  factory Achievement.fromMap(Map<String, dynamic> map) {
    return Achievement(
      id: map['id'],
      userId: map['user_id'],
      achievementType: map['achievement_type'],
      unlockedAt: DateTime.fromMillisecondsSinceEpoch(map['unlocked_at']),
    );
  }
}
