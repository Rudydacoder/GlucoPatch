class Medication {
  final String id;
  final String name;
  final String dosage;
  final String unit; // mg, ml, pills
  final int frequency; // 1 for once, 2 for twice daily
  final List<String> times; // ["08:00", "20:00"]
  final bool notify;

  Medication({
    required this.id,
    required this.name,
    required this.dosage,
    this.unit = 'mg',
    required this.frequency,
    required this.times,
    this.notify = true,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'dosage': double.tryParse(dosage) ?? 0.0, // Convert String to REAL
      'frequency': frequency == 1
          ? 'Once Daily'
          : 'Twice Daily', // Convert int to TEXT
      'times': times.join(','), // List to TEXT
      // 'notify' is not in the requested schema, so omitting or handling separately if needed.
      // User schema: id, name, dosage, frequency, times.
    };
  }

  factory Medication.fromMap(Map<String, dynamic> map) {
    // Determine frequency int from TEXT
    int freq = 1;
    if (map['frequency'] == 'Twice Daily') freq = 2;

    return Medication(
      id: map['id'],
      name: map['name'],
      dosage: (map['dosage'] as num)
          .toString(), // Convert REAL to String for UI
      frequency: freq,
      times: (map['times'] as String).split(','),
      notify: true, // Default to true as it's not in DB
    );
  }
}
