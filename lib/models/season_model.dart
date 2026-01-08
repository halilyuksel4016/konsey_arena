class SeasonModel {
  final String id;
  final String name;
  final DateTime startDate;
  final DateTime? endDate;
  final bool isActive;
  final int totalWeeks;

  SeasonModel({
    required this.id,
    required this.name,
    required this.startDate,
    this.endDate,
    this.isActive = true,
    required this.totalWeeks,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'isActive': isActive,
      'totalWeeks': totalWeeks,
    };
  }

  factory SeasonModel.fromMap(Map<String, dynamic> map) {
    return SeasonModel(
      id: map['id'],
      name: map['name'],
      startDate: DateTime.parse(map['startDate']),
      endDate: map['endDate'] != null ? DateTime.parse(map['endDate']) : null,
      isActive: map['isActive'] ?? true,
      totalWeeks: map['totalWeeks'],
    );
  }
}
