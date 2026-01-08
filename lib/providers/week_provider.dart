import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../models/week_model.dart';
import '../models/season_model.dart';

class WeekProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  SeasonModel? _activeSeason;
  WeekModel? _activeWeek;
  bool _isLoading = false;
  String? _errorMessage;

  SeasonModel? get activeSeason => _activeSeason;
  WeekModel? get activeWeek => _activeWeek;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadActiveSeasonAndWeek() async {
    _isLoading = true;
    notifyListeners();

    try {
      _activeSeason = await _firestoreService.getActiveSeason();
      if (_activeSeason != null) {
        _activeWeek = await _firestoreService.getActiveWeek(_activeSeason!.id);
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // EKSİK METODLARI EKLEYELİM
  Future<bool> completeWeek() async {
    if (_activeWeek == null) return false;
    _isLoading = true;
    notifyListeners();
    try {
      await _firestoreService.updateWeek(_activeWeek!.id, {
        'isCompleted': true,
        'isActive': false,
      });
      _activeWeek = WeekModel(
        id: _activeWeek!.id,
        weekNumber: _activeWeek!.weekNumber,
        startDate: _activeWeek!.startDate,
        endDate: _activeWeek!.endDate,
        isActive: false,
        isCompleted: true,
        seasonId: _activeWeek!.seasonId,
      );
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

  Future<bool> startNewWeek(WeekModel newWeek) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _firestoreService.addWeek(newWeek);
      _activeWeek = newWeek;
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
