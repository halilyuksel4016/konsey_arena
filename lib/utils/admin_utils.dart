import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AdminUtils {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // Kullanıcı admin mi kontrol et
  static Future<bool> isUserAdmin() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return false;

      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      if (userDoc.exists) {
        final userData = userDoc.data() as Map<String, dynamic>?;
        return userData?['isAdmin'] == true;
      }
      return false;
    } catch (e) {
      debugPrint('Admin kontrol hatası: $e');
      return false;
    }
  }

  // Sadece admin erişimi için kontrol
  static Future<bool> requireAdminAccess(BuildContext context) async {
    final isAdmin = await isUserAdmin();

    if (!isAdmin) {
      // Admin değilse uyarı göster ve ana sayfaya yönlendir
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bu sayfaya sadece adminler erişebilir'),
            backgroundColor: Colors.red,
          ),
        );
        Navigator.of(context).pop();
      }
      return false;
    }
    return true;
  }

  // Admin için hızlı işlemler
  static Future<void> createInitialData() async {
    try {
      // İlk sezonu oluştur (eğer yoksa)
      final seasonSnapshot = await _firestore
          .collection('seasons')
          .where('isActive', isEqualTo: true)
          .limit(1)
          .get();

      if (seasonSnapshot.docs.isEmpty) {
        final newSeason = <String, dynamic>{
          'id': 'season-${DateTime.now().year}-1',
          'name': '${DateTime.now().year} Sezonu',
          'startDate': DateTime.now(),
          'isActive': true,
          'totalWeeks': 34,
          'endDate': null,
        };

        await _firestore
            .collection('seasons')
            .doc(newSeason['id'] as String)
            .set(newSeason);
      }

      // İlk haftayı oluştur (eğer yoksa)
      final activeSeasonSnapshot = await _firestore
          .collection('seasons')
          .where('isActive', isEqualTo: true)
          .limit(1)
          .get();

      if (activeSeasonSnapshot.docs.isNotEmpty) {
        final seasonId = activeSeasonSnapshot.docs.first.id;

        final weekSnapshot = await _firestore
            .collection('weeks')
            .where('seasonId', isEqualTo: seasonId)
            .where('isActive', isEqualTo: true)
            .limit(1)
            .get();

        if (weekSnapshot.docs.isEmpty) {
          final newWeek = <String, dynamic>{
            'id': 'week-1',
            'weekNumber': 1,
            'startDate': DateTime.now(),
            'endDate': DateTime.now().add(const Duration(days: 7)),
            'isActive': true,
            'isCompleted': false,
            'seasonId': seasonId,
            'pointsCalculated': false,
          };

          await _firestore
              .collection('weeks')
              .doc(newWeek['id'] as String)
              .set(newWeek);
        }
      }
    } catch (e) {
      debugPrint('İlk veri oluşturma hatası: $e');
    }
  }

  // Test verisi oluştur (geliştirme için)
  static Future<void> createTestData(String weekId) async {
    try {
      // 7 test maçı oluştur
      final matches = [
        {
          'teamHome': 'Galatasaray',
          'teamAway': 'Fenerbahçe',
          'matchTime': DateTime.now().add(const Duration(days: 1)),
        },
        {
          'teamHome': 'Beşiktaş',
          'teamAway': 'Trabzonspor',
          'matchTime': DateTime.now().add(const Duration(days: 2)),
        },
        {
          'teamHome': 'Başakşehir',
          'teamAway': 'Konyaspor',
          'matchTime': DateTime.now().add(const Duration(days: 3)),
        },
        {
          'teamHome': 'Antalyaspor',
          'teamAway': 'Sivasspor',
          'matchTime': DateTime.now().add(const Duration(days: 4)),
        },
        {
          'teamHome': 'Adana Demirspor',
          'teamAway': 'Kayserispor',
          'matchTime': DateTime.now().add(const Duration(days: 5)),
        },
        {
          'teamHome': 'Gaziantep FK',
          'teamAway': 'Hatayspor',
          'matchTime': DateTime.now().add(const Duration(days: 6)),
        },
        {
          'teamHome': 'Alanyaspor',
          'teamAway': 'Kasımpaşa',
          'matchTime': DateTime.now().add(const Duration(days: 7)),
        },
      ];

      for (int i = 0; i < matches.length; i++) {
        final matchData = matches[i];
        final matchId = 'match-$weekId-${i + 1}';

        await _firestore.collection('matches').doc(matchId).set({
          'id': matchId,
          'teamHome': matchData['teamHome'] as String,
          'teamAway': matchData['teamAway'] as String,
          'matchTime': matchData['matchTime'] as DateTime,
          'homeScore': null,
          'awayScore': null,
          'isCompleted': false,
          'weekId': weekId,
          'weekNumber': int.parse(weekId.split('-').last),
        });
      }

      // Test anketi oluştur
      final pollId = 'poll-$weekId-1';
      await _firestore.collection('polls').doc(pollId).set({
        'id': pollId,
        'question': 'Hangi takım bu hafta en çok gol atar?',
        'options': ['Galatasaray', 'Fenerbahçe', 'Beşiktaş', 'Diğer'],
        'votes': {},
        'correctOptionIndex': null,
        'startTime': DateTime.now(),
        'endTime': DateTime.now().add(const Duration(days: 7)),
        'weekId': weekId,
        'isCompleted': false,
      });

      debugPrint('Test verileri oluşturuldu: 7 maç ve 1 anket');
    } catch (e) {
      debugPrint('Test verisi oluşturma hatası: $e');
    }
  }
}
