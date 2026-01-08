import 'package:flutter/material.dart';

class MatchModel {
  final String id;
  final String teamHome;
  final String teamAway;
  final DateTime matchTime;
  final int? homeScore;
  final int? awayScore;
  final bool isCompleted;
  final String weekId;
  final int weekNumber;

  MatchModel({
    required this.id,
    required this.teamHome,
    required this.teamAway,
    required this.matchTime,
    this.homeScore,
    this.awayScore,
    this.isCompleted = false,
    required this.weekId,
    required this.weekNumber,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'teamHome': teamHome,
      'teamAway': teamAway,
      'matchTime': matchTime.toIso8601String(),
      'homeScore': homeScore,
      'awayScore': awayScore,
      'isCompleted': isCompleted,
      'weekId': weekId,
      'weekNumber': weekNumber,
    };
  }

  factory MatchModel.fromMap(Map<String, dynamic> map) {
    return MatchModel(
      id: map['id'],
      teamHome: map['teamHome'],
      teamAway: map['teamAway'],
      matchTime: DateTime.parse(map['matchTime']),
      homeScore: map['homeScore'],
      awayScore: map['awayScore'],
      isCompleted: map['isCompleted'] ?? false,
      weekId: map['weekId'],
      weekNumber: map['weekNumber'],
    );
  }

  bool get isLocked => DateTime.now().isAfter(matchTime);
  bool get canPredict => !isLocked && !isCompleted;

  String get formattedTime {
    return '${matchTime.hour}:${matchTime.minute.toString().padLeft(2, '0')}';
  }

  String get formattedDate {
    return '${matchTime.day}/${matchTime.month}/${matchTime.year}';
  }

  String get status {
    if (isCompleted) return 'Tamamlandı';
    if (isLocked) return 'Başladı';
    return 'Tahmin Açık';
  }

  Color get statusColor {
    if (isCompleted) return Colors.green;
    if (isLocked) return Colors.orange;
    return Colors.blue;
  }
}
