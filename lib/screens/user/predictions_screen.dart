import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/match_provider.dart';
import '../../providers/week_provider.dart';
import '../../services/firestore_service.dart';
import '../../models/prediction_model.dart';

class PredictionsScreen extends StatefulWidget {
  const PredictionsScreen({super.key});

  @override
  State<PredictionsScreen> createState() => _PredictionsScreenState();
}

class _PredictionsScreenState extends State<PredictionsScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final Map<String, PredictionModel> _userPredictions = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPredictions();
    });
  }

  Future<void> _loadPredictions() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;

    if (user != null) {
      try {
        _firestoreService.getUserPredictions(user.id).listen((predictions) {
          setState(() {
            _userPredictions.clear();
            for (var prediction in predictions) {
              _userPredictions[prediction.matchId] = prediction;
            }
            _isLoading = false;
          });
        });
      } catch (e) {
        setState(() {
          _isLoading = false;
        });
      }
    } else {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Widget _buildPredictionInput(
      String matchId, String homeTeam, String awayTeam) {
    final prediction = _userPredictions[matchId];
    final homeController = TextEditingController(
      text: prediction?.predictedHomeScore.toString() ?? '',
    );
    final awayController = TextEditingController(
      text: prediction?.predictedAwayScore.toString() ?? '',
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$homeTeam vs $awayTeam',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: homeController,
                    decoration: InputDecoration(
                      labelText: homeTeam,
                      border: const OutlineInputBorder(),
                      suffixText: 'skor',
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    '-',
                    style: TextStyle(fontSize: 24),
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: awayController,
                    decoration: InputDecoration(
                      labelText: awayTeam,
                      border: const OutlineInputBorder(),
                      suffixText: 'skor',
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                if (prediction != null)
                  Chip(
                    label: Text('${prediction.pointsEarned ?? 0} puan'),
                    backgroundColor: Colors.green,
                  ),
                const Spacer(),
                ElevatedButton(
                  onPressed: () {
                    _savePrediction(
                      matchId,
                      int.tryParse(homeController.text) ?? 0,
                      int.tryParse(awayController.text) ?? 0,
                    );
                  },
                  child: const Text('Kaydet'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _savePrediction(
      String matchId, int homeScore, int awayScore) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final user = authProvider.currentUser;

    if (user == null) return;

    try {
      final prediction = PredictionModel(
        id: _firestoreService.generateId(),
        userId: user.id,
        matchId: matchId,
        predictedHomeScore: homeScore,
        predictedAwayScore: awayScore,
        predictedAt: DateTime.now(),
      );

      await _firestoreService.addPrediction(prediction);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tahmininiz kaydedildi!'),
            backgroundColor: Colors.green,
          ),
        );
      }

      setState(() {
        _userPredictions[matchId] = prediction;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hata: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final matchProvider = Provider.of<MatchProvider>(context);
    final weekProvider = Provider.of<WeekProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);

    final user = authProvider.currentUser;
    final activeWeek = weekProvider.activeWeek;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tahminlerim'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadPredictions,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : user == null
              ? const Center(child: Text('Lütfen giriş yapın'))
              : activeWeek == null
                  ? const Center(child: Text('Aktif hafta bulunamadı'))
                  : matchProvider.matches.isEmpty
                      ? const Center(child: Text('Maç bulunamadı'))
                      : RefreshIndicator(
                          onRefresh: _loadPredictions,
                          child: ListView(
                            padding: const EdgeInsets.all(16.0),
                            children: [
                              Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${activeWeek.weekNumber}. Hafta Tahminleri',
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        '${matchProvider.matches.length} maç için tahmin yapabilirsiniz',
                                        style:
                                            const TextStyle(color: Colors.grey),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              ...matchProvider.matches.map((match) {
                                return _buildPredictionInput(
                                  match.id,
                                  match.teamHome,
                                  match.teamAway,
                                );
                              }),
                            ],
                          ),
                        ),
    );
  }
}
