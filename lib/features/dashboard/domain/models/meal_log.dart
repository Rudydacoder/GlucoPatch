class MealLog {
  final String id;
  final String name;
  final DateTime timestamp;
  final double carbs;
  final double protein;
  final double fat;
  final int calories;
  final String photoUrl;
  final double glycemicScore;
  final double predictedSpike;
  final double actualSpike;

  MealLog({
    required this.id,
    required this.name,
    required this.timestamp,
    required this.carbs,
    required this.protein,
    required this.fat,
    required this.calories,
    required this.photoUrl,
    required this.glycemicScore,
    required this.predictedSpike,
    required this.actualSpike,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'carbs': carbs,
      'protein': protein,
      'fat': fat,
      'calories': calories,
      'photo_url': photoUrl,
      'glycemic_score': glycemicScore,
      'predicted_spike': predictedSpike,
      'actual_spike': actualSpike,
    };
  }

  factory MealLog.fromMap(Map<String, dynamic> map) {
    return MealLog(
      id: map['id'],
      name: map['name'],
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp']),
      carbs: map['carbs'],
      protein: map['protein'],
      fat: map['fat'],
      calories: map['calories'],
      photoUrl: map['photo_url'],
      glycemicScore: map['glycemic_score'],
      predictedSpike: map['predicted_spike'],
      actualSpike: map['actual_spike'],
    );
  }
}
