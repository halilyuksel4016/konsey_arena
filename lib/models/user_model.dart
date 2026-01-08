class UserModel {
  final String id;
  final String username;
  final String email;
  final int totalPoints;
  final int totalCorrectPredictions;
  final int totalCorrectPolls;
  final String? profileImageUrl;
  final bool isAdmin;
  final DateTime createdAt;
  final int seasonPoints;
  final int weeklyPoints;

  UserModel({
    required this.id,
    required this.username,
    required this.email,
    this.totalPoints = 0,
    this.totalCorrectPredictions = 0,
    this.totalCorrectPolls = 0,
    this.profileImageUrl,
    this.isAdmin = false,
    required this.createdAt,
    this.seasonPoints = 0,
    this.weeklyPoints = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'totalPoints': totalPoints,
      'totalCorrectPredictions': totalCorrectPredictions,
      'totalCorrectPolls': totalCorrectPolls,
      'profileImageUrl': profileImageUrl,
      'isAdmin': isAdmin,
      'createdAt': createdAt.toIso8601String(),
      'seasonPoints': seasonPoints,
      'weeklyPoints': weeklyPoints,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] ?? '',
      username: map['username'] ?? '',
      email: map['email'] ?? '',
      totalPoints: map['totalPoints'] ?? 0,
      totalCorrectPredictions: map['totalCorrectPredictions'] ?? 0,
      totalCorrectPolls: map['totalCorrectPolls'] ?? 0,
      profileImageUrl: map['profileImageUrl'],
      isAdmin: map['isAdmin'] ?? false,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
      seasonPoints: map['seasonPoints'] ?? 0,
      weeklyPoints: map['weeklyPoints'] ?? 0,
    );
  }

  factory UserModel.fromFirestore(String docId, Map<String, dynamic> map) {
    return UserModel(
      id: docId,
      username: map['username'] ?? '',
      email: map['email'] ?? '',
      totalPoints: map['totalPoints'] ?? 0,
      totalCorrectPredictions: map['totalCorrectPredictions'] ?? 0,
      totalCorrectPolls: map['totalCorrectPolls'] ?? 0,
      profileImageUrl: map['profileImageUrl'],
      isAdmin: map['isAdmin'] ?? false,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
      seasonPoints: map['seasonPoints'] ?? 0,
      weeklyPoints: map['weeklyPoints'] ?? 0,
    );
  }
}
