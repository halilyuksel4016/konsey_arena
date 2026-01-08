import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../models/match_model.dart';

class MatchProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  List<MatchModel> _matches = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<MatchModel> get matches => _matches;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void loadActiveWeekMatches(String weekId) {
    _isLoading = true;
    notifyListeners();

    _firestoreService.getActiveWeekMatches(weekId).listen((matches) {
      _matches = matches;
      _isLoading = false;
      notifyListeners();
    }, onError: (error) {
      _errorMessage = error.toString();
      _isLoading = false;
      notifyListeners();
    });
  }

  // EKSİK METODLARI EKLEYELİM
  Future<bool> addMatch(MatchModel match) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _firestoreService.addMatch(match);
      _matches.add(match);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> enterMatchResults({
    required String matchId,
    required int homeScore,
    required int awayScore,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _firestoreService.updateMatch(matchId, {
        'homeScore': homeScore,
        'awayScore': awayScore,
        'isCompleted': true,
      });

      // Listede ilgili maçı güncelle
      int index = _matches.indexWhere((match) => match.id == matchId);
      if (index != -1) {
        _matches[index] = MatchModel(
          id: _matches[index].id,
          teamHome: _matches[index].teamHome,
          teamAway: _matches[index].teamAway,
          matchTime: _matches[index].matchTime,
          homeScore: homeScore,
          awayScore: awayScore,
          isCompleted: true,
          weekId: _matches[index].weekId,
          weekNumber: _matches[index].weekNumber,
        );
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
