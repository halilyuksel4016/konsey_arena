import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/match_provider.dart';
import '../../providers/poll_provider.dart';
import '../../models/match_model.dart';
import '../../models/poll_model.dart';

class EnterResultsScreen extends StatefulWidget {
  const EnterResultsScreen({super.key});

  @override
  State<EnterResultsScreen> createState() => _EnterResultsScreenState();
}

class _EnterResultsScreenState extends State<EnterResultsScreen> {
  final Map<String, TextEditingController> _scoreControllers = {};
  final Map<String, int?> _pollResults = {};

  @override
  void initState() {
    super.initState();
    _initializeControllers();
  }

  void _initializeControllers() {
    final matchProvider = context.read<MatchProvider>();
    final pollProvider = context.read<PollProvider>();

    for (final match in matchProvider.matches) {
      if (!match.isCompleted) {
        _scoreControllers['${match.id}_home'] = TextEditingController();
        _scoreControllers['${match.id}_away'] = TextEditingController();
      }
    }

    for (final poll in pollProvider.polls) {
      if (!poll.isCompleted) {
        _pollResults[poll.id] = null;
      }
    }
  }

  Future<void> _enterMatchResults(String matchId) async {
    final homeController = _scoreControllers['${matchId}_home'];
    final awayController = _scoreControllers['${matchId}_away'];
    final matchProvider = context.read<MatchProvider>();

    if (homeController == null || awayController == null) {
      return;
    }

    final homeScore = int.tryParse(homeController.text);
    final awayScore = int.tryParse(awayController.text);

    if (homeScore == null || awayScore == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen geçerli skorlar girin'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final success = await matchProvider.enterMatchResults(
      matchId: matchId,
      homeScore: homeScore,
      awayScore: awayScore,
    );
    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Maç sonuçları kaydedildi'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  Future<void> _enterPollResults(String pollId) async {
    final pollProvider = context.read<PollProvider>();
    final selectedOption = _pollResults[pollId];

    if (selectedOption == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen doğru seçeneği seçin'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final success = await pollProvider.enterPollResults(
      pollId: pollId,
      correctOptionIndex: selectedOption,
    );
    if (mounted) {
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Anket sonuçları kaydedildi'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  Future<void> _enterAllResults() async {
    final matchProvider = context.read<MatchProvider>();
    final pollProvider = context.read<PollProvider>();

    bool allSuccessful = true;

    // Maç sonuçlarını kaydet
    for (final match in matchProvider.matches) {
      if (!match.isCompleted) {
        final homeController = _scoreControllers['${match.id}_home'];
        final awayController = _scoreControllers['${match.id}_away'];

        if (homeController != null && awayController != null) {
          final homeScore = int.tryParse(homeController.text);
          final awayScore = int.tryParse(awayController.text);

          if (homeScore != null && awayScore != null) {
            final success = await matchProvider.enterMatchResults(
              matchId: match.id,
              homeScore: homeScore,
              awayScore: awayScore,
            );
            if (!success) allSuccessful = false;
          } else {
            allSuccessful = false;
          }
        }
      }
    }

    // Anket sonuçlarını kaydet
    for (final poll in pollProvider.polls) {
      if (!poll.isCompleted) {
        final selectedOption = _pollResults[poll.id];
        if (selectedOption != null) {
          final success = await pollProvider.enterPollResults(
            pollId: poll.id,
            correctOptionIndex: selectedOption,
          );
          if (!success) allSuccessful = false;
        } else {
          allSuccessful = false;
        }
      }
    }
    if (mounted) {
      if (allSuccessful) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tüm sonuçlar kaydedildi'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bazı sonuçlar kaydedilemedi'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final matchProvider = Provider.of<MatchProvider>(context);
    final pollProvider = Provider.of<PollProvider>(context);

    final incompleteMatches =
        matchProvider.matches.where((match) => !match.isCompleted).toList();
    final incompletePolls =
        pollProvider.polls.where((poll) => !poll.isCompleted).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sonuç Gir'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _enterAllResults,
            tooltip: 'Tüm Sonuçları Kaydet',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Maç sonuçları
            if (incompleteMatches.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Maç Sonuçları',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...incompleteMatches
                      .map((match) => _buildMatchResultCard(match)),
                  const SizedBox(height: 20),
                ],
              ),

            // Anket sonuçları
            if (incompletePolls.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Anket Sonuçları',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...incompletePolls.map((poll) => _buildPollResultCard(poll)),
                  const SizedBox(height: 20),
                ],
              ),

            // Hiç sonuç girilecek şey yoksa
            if (incompleteMatches.isEmpty && incompletePolls.isEmpty)
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.check_circle,
                        size: 80, color: Colors.green),
                    const SizedBox(height: 20),
                    const Text(
                      'Tüm sonuçlar girilmiş',
                      style: TextStyle(fontSize: 18, color: Colors.green),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Girilecek sonuç kalmadı',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMatchResultCard(MatchModel match) {
    final homeController = _scoreControllers['${match.id}_home'];
    final awayController = _scoreControllers['${match.id}_away'];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Maç bilgisi
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        match.teamHome,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Ev Sahibi',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      Text(
                        match.formattedTime,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.orange,
                        ),
                      ),
                      Text(
                        match.formattedDate,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.orange,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        match.teamAway,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Deplasman',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Skor girişi
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 80,
                  child: TextField(
                    controller: homeController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    decoration: const InputDecoration(
                      labelText: 'Skor',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text(
                    '-',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ),
                SizedBox(
                  width: 80,
                  child: TextField(
                    controller: awayController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    decoration: const InputDecoration(
                      labelText: 'Skor',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Kaydet butonu
            ElevatedButton.icon(
              icon: const Icon(Icons.save),
              label: const Text('Sonuçları Kaydet'),
              onPressed: () => _enterMatchResults(match.id),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPollResultCard(PollModel poll) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Anket sorusu
            Text(
              poll.question,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Bitiş: ${poll.endTime.day}/${poll.endTime.month}/${poll.endTime.year} ${poll.endTime.hour}:${poll.endTime.minute.toString().padLeft(2, '0')}',
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),

            // Seçenekler
            const Text(
              'Doğru Seçeneği Seçin:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ...poll.options.asMap().entries.map((entry) {
              final index = entry.key;
              final option = entry.value;
              return RadioListTile<int>(
                title: Text(option),
                value: index,
                groupValue: _pollResults[poll.id],
                onChanged: (value) {
                  setState(() {
                    _pollResults[poll.id] = value;
                  });
                },
              );
            }),
            const SizedBox(height: 10),

            // Oylama istatistikleri
            if (poll.votes.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(),
                  const SizedBox(height: 10),
                  const Text(
                    'Oylama İstatistikleri:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ...poll.options.asMap().entries.map((entry) {
                    final index = entry.key;
                    final option = entry.value;
                    final percentage = poll.getOptionPercentage(index);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(option),
                                const SizedBox(height: 4),
                                LinearProgressIndicator(
                                  value: percentage / 100,
                                  backgroundColor: Colors.grey.shade200,
                                  color: Colors.deepPurple,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text('${percentage.toStringAsFixed(1)}%'),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            const SizedBox(height: 16),

            // Kaydet butonu
            ElevatedButton.icon(
              icon: const Icon(Icons.save),
              label: const Text('Sonucu Kaydet'),
              onPressed: () => _enterPollResults(poll.id),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    for (final controller in _scoreControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }
}
