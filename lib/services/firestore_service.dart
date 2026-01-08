import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/match_model.dart';
import '../models/poll_model.dart';
import '../models/prediction_model.dart';
import '../models/week_model.dart';
import '../models/season_model.dart';
import '../models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Kullanıcı işlemleri - DÜZELTİLDİ
  Future<void> createUser(UserModel user) async {
    await _firestore.collection('users').doc(user.id).set(user.toMap());
  }

  Future<UserModel?> getUser(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        return UserModel.fromFirestore(doc.id, doc.data()!);
      }
      return null;
    } catch (e) {
      print('Kullanıcı getirme hatası: $e');
      return null;
    }
  }

  Future<void> updateUser(String userId, Map<String, dynamic> data) async {
    await _firestore.collection('users').doc(userId).update(data);
  }

  // Maç işlemleri - DÜZELTİLDİ
  Stream<List<MatchModel>> getActiveWeekMatches(String weekId) {
    return _firestore
        .collection('matches')
        .where('weekId', isEqualTo: weekId)
        .orderBy('matchTime')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MatchModel.fromMap(doc.data()))
            .toList());
  }

  Future<void> addMatch(MatchModel match) async {
    await _firestore.collection('matches').doc(match.id).set(match.toMap());
  }

  Future<void> updateMatch(String matchId, Map<String, dynamic> data) async {
    await _firestore.collection('matches').doc(matchId).update(data);
  }

  // Tahmin işlemleri
  Future<void> addPrediction(PredictionModel prediction) async {
    await _firestore
        .collection('predictions')
        .doc(prediction.id)
        .set(prediction.toMap());
  }

  Stream<List<PredictionModel>> getUserPredictions(String userId) {
    return _firestore
        .collection('predictions')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PredictionModel.fromMap(doc.data()))
            .toList());
  }

  Future<PredictionModel?> getUserPredictionForMatch(
      String userId, String matchId) async {
    try {
      final snapshot = await _firestore
          .collection('predictions')
          .where('userId', isEqualTo: userId)
          .where('matchId', isEqualTo: matchId)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return PredictionModel.fromMap(snapshot.docs.first.data());
      }
      return null;
    } catch (e) {
      print('Tahmin getirme hatası: $e');
      return null;
    }
  }

  // Anket işlemleri
  Stream<List<PollModel>> getActivePolls(String weekId) {
    return _firestore
        .collection('polls')
        .where('weekId', isEqualTo: weekId)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => PollModel.fromMap(doc.data())).toList());
  }

  Future<void> addPoll(PollModel poll) async {
    await _firestore.collection('polls').doc(poll.id).set(poll.toMap());
  }

  Future<void> updatePoll(String pollId, Map<String, dynamic> data) async {
    await _firestore.collection('polls').doc(pollId).update(data);
  }

  // Oylama işlemi - YENİ EKLENDİ
  Future<bool> voteInPoll(String pollId, String userId, int optionIndex) async {
    try {
      await _firestore.collection('polls').doc(pollId).update({
        'votes.$userId': optionIndex,
      });
      return true;
    } catch (e) {
      print('Oylama hatası: $e');
      return false;
    }
  }

  // Hafta işlemleri
  Future<void> addWeek(WeekModel week) async {
    await _firestore.collection('weeks').doc(week.id).set(week.toMap());
  }

  Future<void> updateWeek(String weekId, Map<String, dynamic> data) async {
    await _firestore.collection('weeks').doc(weekId).update(data);
  }

  // Hafta ve Sezon işlemleri
  Future<SeasonModel?> getActiveSeason() async {
    try {
      final snapshot = await _firestore
          .collection('seasons')
          .where('isActive', isEqualTo: true)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return SeasonModel.fromMap(snapshot.docs.first.data());
      }
      return null;
    } catch (e) {
      print('Aktif sezon getirme hatası: $e');
      return null;
    }
  }

  Future<WeekModel?> getActiveWeek(String seasonId) async {
    try {
      final snapshot = await _firestore
          .collection('weeks')
          .where('seasonId', isEqualTo: seasonId)
          .where('isActive', isEqualTo: true)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        return WeekModel.fromMap(snapshot.docs.first.data());
      }
      return null;
    } catch (e) {
      print('Aktif hafta getirme hatası: $e');
      return null;
    }
  }

  // Sıralama işlemleri - DÜZELTİLDİ
  Stream<List<UserModel>> getLeaderboard() {
    return _firestore
        .collection('users')
        .orderBy('totalPoints', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => UserModel.fromFirestore(doc.id, doc.data()))
            .toList());
  }

  // ID oluşturma
  String generateId() {
    return _firestore.collection('temp').doc().id;
  }

  // Tüm haftaları getir
  Stream<List<WeekModel>> getWeeksBySeason(String seasonId) {
    return _firestore
        .collection('weeks')
        .where('seasonId', isEqualTo: seasonId)
        .orderBy('weekNumber')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => WeekModel.fromMap(doc.data())).toList());
  }

  // Tüm sezonları getir
  Stream<List<SeasonModel>> getAllSeasons() {
    return _firestore
        .collection('seasons')
        .orderBy('startDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => SeasonModel.fromMap(doc.data()))
            .toList());
  }

  // PUAN HESAPLAMA METODLARI
  Future<void> calculatePointsForWeek(String weekId) async {
    try {
      // 1. Haftanın maçlarını al
      final matchesSnapshot = await _firestore
          .collection('matches')
          .where('weekId', isEqualTo: weekId)
          .where('isCompleted', isEqualTo: true)
          .get();

      if (matchesSnapshot.docs.isEmpty) {
        throw Exception('Bu haftada tamamlanmış maç yok');
      }

      // 2. Haftanın anketini al
      final pollsSnapshot = await _firestore
          .collection('polls')
          .where('weekId', isEqualTo: weekId)
          .where('isCompleted', isEqualTo: true)
          .limit(1)
          .get();

      PollModel? weekPoll;
      if (pollsSnapshot.docs.isNotEmpty) {
        weekPoll = PollModel.fromMap(pollsSnapshot.docs.first.data());
      }

      // 3. Tüm kullanıcıları al
      final usersSnapshot = await _firestore.collection('users').get();

      // 4. Her kullanıcı için puan hesapla
      for (final userDoc in usersSnapshot.docs) {
        final userId = userDoc.id;
        final userData = userDoc.data();
        int weeklyPoints = 0;
        int correctPredictionsCount = 0;
        int correctPollsCount = 0;

        // MAÇ TAHMİNLERİNİ HESAPLA
        for (final matchDoc in matchesSnapshot.docs) {
          final match = MatchModel.fromMap(matchDoc.data());

          // Kullanıcının bu maç için tahminini al
          final predictionSnapshot = await _firestore
              .collection('predictions')
              .where('userId', isEqualTo: userId)
              .where('matchId', isEqualTo: match.id)
              .limit(1)
              .get();

          if (predictionSnapshot.docs.isNotEmpty) {
            final prediction =
                PredictionModel.fromMap(predictionSnapshot.docs.first.data());

            // PUAN HESAPLAMA MANTIĞI

            // 1. Skor birebir doğru mu? (+1 puan)
            if (match.homeScore == prediction.predictedHomeScore &&
                match.awayScore == prediction.predictedAwayScore) {
              weeklyPoints += 1;
              correctPredictionsCount += 1;

              // Tahmin dokümanına puanı kaydet
              await _firestore
                  .collection('predictions')
                  .doc(prediction.id)
                  .update({'pointsEarned': 1});
            } else {
              await _firestore
                  .collection('predictions')
                  .doc(prediction.id)
                  .update({'pointsEarned': 0});
            }
          }
        }

        // 7 maçtan en az 6'sının SONUCU doğru mu? (+1 puan)
        if (matchesSnapshot.docs.length >= 7) {
          int correctResultsCount = 0;

          for (final matchDoc in matchesSnapshot.docs) {
            final match = MatchModel.fromMap(matchDoc.data());

            final predictionSnapshot = await _firestore
                .collection('predictions')
                .where('userId', isEqualTo: userId)
                .where('matchId', isEqualTo: match.id)
                .limit(1)
                .get();

            if (predictionSnapshot.docs.isNotEmpty) {
              final prediction =
                  PredictionModel.fromMap(predictionSnapshot.docs.first.data());

              // Maç sonucunu kontrol et (galibiyet/beraberlik)
              final actualResult =
                  _getMatchResult(match.homeScore!, match.awayScore!);
              final predictedResult = _getMatchResult(
                  prediction.predictedHomeScore, prediction.predictedAwayScore);

              if (actualResult == predictedResult) {
                correctResultsCount++;
              }
            }
          }

          if (correctResultsCount >= 6) {
            weeklyPoints += 1;
          }
        }

        // ANKET PUANI HESAPLA
        if (weekPoll != null && weekPoll.correctOptionIndex != null) {
          final userVote = weekPoll.getUserVote(userId);

          if (userVote != null && userVote == weekPoll.correctOptionIndex) {
            weeklyPoints += 1;
            correctPollsCount += 1;
          }
        }

        // KULLANICI PUANLARINI GÜNCELLE
        if (weeklyPoints > 0) {
          final currentTotal = userData['totalPoints'] ?? 0;
          final currentSeason = userData['seasonPoints'] ?? 0;
          final currentCorrectPredictions =
              userData['totalCorrectPredictions'] ?? 0;
          final currentCorrectPolls = userData['totalCorrectPolls'] ?? 0;

          await _firestore.collection('users').doc(userId).update({
            'totalPoints': currentTotal + weeklyPoints,
            'seasonPoints': currentSeason + weeklyPoints,
            'weeklyPoints': weeklyPoints,
            'totalCorrectPredictions':
                currentCorrectPredictions + correctPredictionsCount,
            'totalCorrectPolls': currentCorrectPolls + correctPollsCount,
          });
        } else {
          // Haftalık puanı 0 olarak güncelle
          await _firestore.collection('users').doc(userId).update({
            'weeklyPoints': 0,
          });
        }
      }

      // 5. Haftayı "puanlar hesaplandı" olarak işaretle
      await _firestore.collection('weeks').doc(weekId).update({
        'pointsCalculated': true,
      });
    } catch (e) {
      throw Exception('Puan hesaplanırken hata: $e');
    }
  }

  // Yardımcı metod: Maç sonucunu belirle
  String _getMatchResult(int homeScore, int awayScore) {
    if (homeScore > awayScore) return 'home_win';
    if (homeScore < awayScore) return 'away_win';
    return 'draw';
  }

  // Kullanıcının bir haftadaki tüm tahminlerini getir
  Future<List<PredictionModel>> getUserWeekPredictions(
      String userId, String weekId) async {
    try {
      // Önce haftanın maçlarını al
      final matchesSnapshot = await _firestore
          .collection('matches')
          .where('weekId', isEqualTo: weekId)
          .get();

      final matchIds = matchesSnapshot.docs.map((doc) => doc.id).toList();

      if (matchIds.isEmpty) return [];

      // Kullanıcının bu maçlar için tahminlerini al
      final predictionsSnapshot = await _firestore
          .collection('predictions')
          .where('userId', isEqualTo: userId)
          .where('matchId', whereIn: matchIds)
          .get();

      return predictionsSnapshot.docs
          .map((doc) => PredictionModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Haftalık tahminler getirilirken hata: $e');
    }
  }

  // Kilit kontrolü: Maç başladı mı?
  Future<bool> isMatchLocked(String matchId) async {
    try {
      final doc = await _firestore.collection('matches').doc(matchId).get();
      if (doc.exists) {
        final match = MatchModel.fromMap(doc.data()!);
        return match.isLocked;
      }
      return false;
    } catch (e) {
      throw Exception('Kilit kontrolü hatası: $e');
    }
  }

  // Hafta kilit kontrolü
  Future<bool> isWeekLocked(String weekId) async {
    try {
      final doc = await _firestore.collection('weeks').doc(weekId).get();
      if (doc.exists) {
        final week = WeekModel.fromMap(doc.data()!);
        return week.isLocked;
      }
      return false;
    } catch (e) {
      throw Exception('Hafta kilit kontrolü hatası: $e');
    }
  }
}
