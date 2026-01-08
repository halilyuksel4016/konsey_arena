class PredictionModel {
  final String id;
  final String userId;
  final String matchId;
  final int predictedHomeScore;
  final int predictedAwayScore;
  final int? pointsEarned;
  final DateTime predictedAt;

  PredictionModel({
    required this.id,
    required this.userId,
    required this.matchId,
    required this.predictedHomeScore,
    required this.predictedAwayScore,
    this.pointsEarned,
    required this.predictedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'matchId': matchId,
      'predictedHomeScore': predictedHomeScore,
      'predictedAwayScore': predictedAwayScore,
      'pointsEarned': pointsEarned,
      'predictedAt': predictedAt.toIso8601String(),
    };
  }

  factory PredictionModel.fromMap(Map<String, dynamic> map) {
    return PredictionModel(
      id: map['id'],
      userId: map['userId'],
      matchId: map['matchId'],
      predictedHomeScore: map['predictedHomeScore'],
      predictedAwayScore: map['predictedAwayScore'],
      pointsEarned: map['pointsEarned'],
      predictedAt: DateTime.parse(map['predictedAt']),
    );
  }

  String get formattedPrediction {
    return '$predictedHomeScore - $predictedAwayScore';
  }
}
