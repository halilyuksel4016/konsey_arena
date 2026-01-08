import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../models/season_model.dart';
import '../models/week_model.dart';

class SeasonProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  List<SeasonModel> _seasons = [];
  SeasonModel? _currentSeason;
  final List<WeekModel> _weeks = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<SeasonModel> get seasons => _seasons;
  SeasonModel? get currentSeason => _currentSeason;
  List<WeekModel> get weeks => _weeks;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadSeasons() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Aktif sezonu yükle
      _currentSeason = await _firestoreService.getActiveSeason();
      if (_currentSeason != null) {
        _seasons = [_currentSeason!];
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createSeason(SeasonModel season) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Yeni sezon oluşturma işlemleri burada olacak
      // Şimdilik sadece local'e ekleyelim
      _seasons.add(season);
      _currentSeason = season;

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

  Future<bool> endSeason(String seasonId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final season = _seasons.firstWhere((s) => s.id == seasonId);
      final index = _seasons.indexWhere((s) => s.id == seasonId);

      if (index != -1) {
        _seasons[index] = SeasonModel(
          id: season.id,
          name: season.name,
          startDate: season.startDate,
          endDate: DateTime.now(),
          isActive: false,
          totalWeeks: season.totalWeeks,
        );
      }

      if (_currentSeason?.id == seasonId) {
        _currentSeason = null;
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

  void setCurrentSeason(SeasonModel season) {
    _currentSeason = season;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
