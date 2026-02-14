class MedicationLog {
  final String id;
  final String medicationId;
  final DateTime scheduledTime;
  final DateTime? actualTime;
  final String status; // 'taken', 'skipped', 'missed'

  MedicationLog({
    required this.id,
    required this.medicationId,
    required this.scheduledTime,
    this.actualTime,
    required this.status,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'medication_id': medicationId,
      'scheduled_time': scheduledTime.millisecondsSinceEpoch,
      'actual_time': actualTime?.millisecondsSinceEpoch,
      'status': status,
    };
  }

  factory MedicationLog.fromMap(Map<String, dynamic> map) {
    return MedicationLog(
      id: map['id'],
      medicationId: map['medication_id'],
      scheduledTime: DateTime.fromMillisecondsSinceEpoch(map['scheduled_time']),
      actualTime: map['actual_time'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['actual_time'])
          : null,
      status: map['status'],
    );
  }
}
