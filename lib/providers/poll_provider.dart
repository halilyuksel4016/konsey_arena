import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../models/poll_model.dart';

class PollProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  List<PollModel> _polls = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<PollModel> get polls => _polls;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void loadActivePolls(String weekId) {
    _isLoading = true;
    notifyListeners();

    _firestoreService.getActivePolls(weekId).listen((polls) {
      _polls = polls;
      _isLoading = false;
      notifyListeners();
    }, onError: (error) {
      _errorMessage = error.toString();
      _isLoading = false;
      notifyListeners();
    });
  }

  // OY VERME METODU - YENİ EKLENDİ
  Future<bool> voteInPoll({
    required String pollId,
    required String userId,
    required int optionIndex,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final success = await _firestoreService.voteInPoll(
        pollId,
        userId,
        optionIndex,
      );

      if (success) {
        // Local state'i güncelle
        final pollIndex = _polls.indexWhere((poll) => poll.id == pollId);
        if (pollIndex != -1) {
          final updatedVotes = Map<String, int>.from(_polls[pollIndex].votes);
          updatedVotes[userId] = optionIndex;

          _polls[pollIndex] = PollModel(
            id: _polls[pollIndex].id,
            question: _polls[pollIndex].question,
            options: _polls[pollIndex].options,
            votes: updatedVotes,
            correctOptionIndex: _polls[pollIndex].correctOptionIndex,
            startTime: _polls[pollIndex].startTime,
            endTime: _polls[pollIndex].endTime,
            weekId: _polls[pollIndex].weekId,
            isCompleted: _polls[pollIndex].isCompleted,
          );
        }
      }

      _isLoading = false;
      notifyListeners();
      return success;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> addPoll(PollModel poll) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _firestoreService.addPoll(poll);
      _polls.add(poll);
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

  Future<bool> enterPollResults({
    required String pollId,
    required int correctOptionIndex,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _firestoreService.updatePoll(pollId, {
        'correctOptionIndex': correctOptionIndex,
        'isCompleted': true,
      });

      // Listede ilgili anketi güncelle
      int index = _polls.indexWhere((poll) => poll.id == pollId);
      if (index != -1) {
        _polls[index] = PollModel(
          id: _polls[index].id,
          question: _polls[index].question,
          options: _polls[index].options,
          votes: _polls[index].votes,
          correctOptionIndex: correctOptionIndex,
          startTime: _polls[index].startTime,
          endTime: _polls[index].endTime,
          weekId: _polls[index].weekId,
          isCompleted: true,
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
