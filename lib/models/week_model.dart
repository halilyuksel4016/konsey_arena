class WeekModel {
  final String id;
  final int weekNumber;
  final DateTime startDate;
  final DateTime endDate;
  final bool isActive;
  final bool isCompleted;
  final String seasonId;

  WeekModel({
    required this.id,
    required this.weekNumber,
    required this.startDate,
    required this.endDate,
    this.isActive = false,
    this.isCompleted = false,
    required this.seasonId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'weekNumber': weekNumber,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'isActive': isActive,
      'isCompleted': isCompleted,
      'seasonId': seasonId,
    };
  }

  factory WeekModel.fromMap(Map<String, dynamic> map) {
    return WeekModel(
      id: map['id'],
      weekNumber: map['weekNumber'],
      startDate: DateTime.parse(map['startDate']),
      endDate: DateTime.parse(map['endDate']),
      isActive: map['isActive'] ?? false,
      isCompleted: map['isCompleted'] ?? false,
      seasonId: map['seasonId'],
    );
  }

  bool get isLocked => DateTime.now().isAfter(endDate) || isCompleted;
}
