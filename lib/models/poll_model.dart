class PollModel {
  final String id;
  final String question;
  final List<String> options;
  final Map<String, int> votes;
  final int? correctOptionIndex;
  final DateTime startTime;
  final DateTime endTime;
  final String weekId;
  final bool isCompleted;

  PollModel({
    required this.id,
    required this.question,
    required this.options,
    this.votes = const {},
    this.correctOptionIndex,
    required this.startTime,
    required this.endTime,
    required this.weekId,
    this.isCompleted = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'question': question,
      'options': options,
      'votes': votes,
      'correctOptionIndex': correctOptionIndex,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'weekId': weekId,
      'isCompleted': isCompleted,
    };
  }

  factory PollModel.fromMap(Map<String, dynamic> map) {
    final votesMap = <String, int>{};
    if (map['votes'] != null && map['votes'] is Map) {
      map['votes'].forEach((key, value) {
        votesMap[key.toString()] =
            value is int ? value : int.tryParse(value.toString()) ?? 0;
      });
    }

    return PollModel(
      id: map['id'],
      question: map['question'],
      options: List<String>.from(map['options']),
      votes: votesMap,
      correctOptionIndex: map['correctOptionIndex'],
      startTime: DateTime.parse(map['startTime']),
      endTime: DateTime.parse(map['endTime']),
      weekId: map['weekId'],
      isCompleted: map['isCompleted'] ?? false,
    );
  }

  bool get isLocked => DateTime.now().isAfter(endTime) || isCompleted;

  Map<int, int> get voteCounts {
    Map<int, int> counts = {};
    for (int i = 0; i < options.length; i++) {
      counts[i] = 0;
    }
    votes.forEach((userId, optionIndex) {
      counts[optionIndex] = (counts[optionIndex] ?? 0) + 1;
    });
    return counts;
  }

  double getOptionPercentage(int optionIndex) {
    if (votes.isEmpty) return 0.0;
    int count = voteCounts[optionIndex] ?? 0;
    return (count / votes.length) * 100;
  }

  bool hasUserVoted(String userId) {
    return votes.containsKey(userId);
  }

  int? getUserVote(String userId) {
    return votes[userId];
  }
}
