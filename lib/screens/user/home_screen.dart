import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/week_provider.dart';
import '../../providers/match_provider.dart';
import '../../providers/poll_provider.dart';
import '../../services/firestore_service.dart';
import '../../models/prediction_model.dart';
import '../../models/match_model.dart'; // EKLENDİ
import '../../models/poll_model.dart'; // EKLENDİ
import 'matches_screen.dart';
import 'poll_screen.dart';
import 'leaderboard_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final Map<String, TextEditingController> _scoreControllers = {};

  final FirestoreService _firestoreService = FirestoreService();

  final List<Widget> _screens = [
    const HomeContent(),
    const MatchesScreen(),
    const PollScreen(),
    const LeaderboardScreen(),
    const ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeData();
    });
  }

  Future<void> _initializeData() async {
    final weekProvider = Provider.of<WeekProvider>(context, listen: false);
    final matchProvider = Provider.of<MatchProvider>(context, listen: false);
    final pollProvider = Provider.of<PollProvider>(context, listen: false);

    await weekProvider.loadActiveSeasonAndWeek();
    if (weekProvider.activeWeek != null) {
      matchProvider.loadActiveWeekMatches(weekProvider.activeWeek!.id);
      pollProvider.loadActivePolls(weekProvider.activeWeek!.id);
      _initializeControllers();
    }
  }

  void _initializeControllers() {
    final matchProvider = context.read<MatchProvider>();
    _scoreControllers.clear();

    for (final match in matchProvider.matches) {
      if (match.canPredict) {
        _scoreControllers['${match.id}_home'] = TextEditingController();
        _scoreControllers['${match.id}_away'] = TextEditingController();
      }
    }
  }

  Future<void> _saveAllPredictions() async {
    final authProvider = context.read<AuthProvider>();
    final matchProvider = context.read<MatchProvider>();
    final user = authProvider.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen giriş yapın'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    bool allSaved = true;
    int savedCount = 0;

    for (final match in matchProvider.matches) {
      if (match.canPredict) {
        final homeController = _scoreControllers['${match.id}_home'];
        final awayController = _scoreControllers['${match.id}_away'];

        if (homeController != null && awayController != null) {
          final homeScore = int.tryParse(homeController.text);
          final awayScore = int.tryParse(awayController.text);

          if (homeScore != null && awayScore != null) {
            try {
              // Önce bu maç için önceki tahmini kontrol et
              final existingPrediction = await _firestoreService
                  .getUserPredictionForMatch(user.id, match.id);

              final prediction = PredictionModel(
                id: existingPrediction?.id ?? _firestoreService.generateId(),
                userId: user.id,
                matchId: match.id,
                predictedHomeScore: homeScore,
                predictedAwayScore: awayScore,
                predictedAt: DateTime.now(),
              );

              await _firestoreService.addPrediction(prediction);
              savedCount++;
            } catch (e) {
              allSaved = false;
              print('Tahmin kaydetme hatası: $e');
            }
          } else {
            allSaved = false;
          }
        }
      }
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(allSaved && savedCount > 0
              ? '$savedCount tahmininiz kaydedildi!'
              : savedCount > 0
                  ? '$savedCount tahmin kaydedildi, bazıları kaydedilemedi.'
                  : 'Hiç tahmin kaydedilemedi.'),
          backgroundColor:
              allSaved && savedCount > 0 ? Colors.green : Colors.orange,
        ),
      );

      if (savedCount > 0) {
        // Kaydetme sonrası controller'ları temizle
        for (final controller in _scoreControllers.values) {
          controller.clear();
        }
      }
    }
  }

  Widget _buildPredictionInput(MatchModel match) {
    final homeController = _scoreControllers['${match.id}_home'];
    final awayController = _scoreControllers['${match.id}_away'];

    if (!match.canPredict) {
      return _buildMatchCard(match, false);
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Maç bilgisi
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        match.teamHome,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'vs',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        match.teamAway,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Tahmin Açık',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Skor girişi
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: homeController,
                    decoration: InputDecoration(
                      labelText: match.teamHome,
                      border: const OutlineInputBorder(),
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    '-',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: awayController,
                    decoration: InputDecoration(
                      labelText: match.teamAway,
                      border: const OutlineInputBorder(),
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Tarih bilgisi
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${match.formattedDate} ${match.formattedTime}',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                Text(
                  'Hafta ${match.weekNumber}',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMatchCard(MatchModel match, bool showStatus) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        match.teamHome,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'vs',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        match.teamAway,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    if (match.isCompleted)
                      Text(
                        '${match.homeScore} - ${match.awayScore}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    else
                      const Text(
                        'VS',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      ),
                    const SizedBox(height: 8),
                    if (showStatus)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: match.statusColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          match.status,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(color: Colors.grey),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${match.formattedDate} ${match.formattedTime}',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                Text(
                  'Hafta ${match.weekNumber}',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    final matchProvider = context.watch<MatchProvider>();
    final hasPredictableMatches =
        matchProvider.matches.any((match) => match.canPredict);

    if (!hasPredictableMatches) return const SizedBox();

    return FloatingActionButton.extended(
      onPressed: _saveAllPredictions,
      icon: const Icon(Icons.save),
      label: const Text('Tahminleri Kaydet'),
      backgroundColor: Colors.deepPurple,
    );
  }

  @override
  void dispose() {
    for (final controller in _scoreControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.deepPurple,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Ana Sayfa',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.sports_soccer),
            label: 'Maçlar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.poll),
            label: 'Anket',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.leaderboard),
            label: 'Sıralama',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
      floatingActionButton:
          _currentIndex == 0 ? _buildFloatingActionButton() : null,
    );
  }
}

class HomeContent extends StatelessWidget {
  const HomeContent({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final weekProvider = Provider.of<WeekProvider>(context);
    final matchProvider = Provider.of<MatchProvider>(context);
    final pollProvider = Provider.of<PollProvider>(context);

    if (authProvider.isLoading || weekProvider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (authProvider.currentUser == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Lütfen giriş yapın'),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pushReplacementNamed(context, '/login');
              },
              child: const Text('Giriş Yap'),
            ),
          ],
        ),
      );
    }

    final user = authProvider.currentUser!;
    final activeWeek = weekProvider.activeWeek;

    return RefreshIndicator(
      onRefresh: () async {
        await weekProvider.loadActiveSeasonAndWeek();
        if (activeWeek != null) {
          matchProvider.loadActiveWeekMatches(activeWeek.id);
          pollProvider.loadActivePolls(activeWeek.id);
        }
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Kullanıcı bilgisi
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.deepPurple,
                      child: Text(
                        user.username.substring(0, 1).toUpperCase(),
                        style: const TextStyle(
                          fontSize: 24,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hoşgeldin, ${user.username}!',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Toplam Puan: ${user.totalPoints}',
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.deepPurple,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Haftalık: ${user.weeklyPoints} | Sezon: ${user.seasonPoints}',
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Hafta bilgisi
            if (activeWeek != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${activeWeek.weekNumber}. Hafta',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Chip(
                            label: Text(
                              activeWeek.isLocked ? 'Kilitli' : 'Aktif',
                              style: const TextStyle(color: Colors.white),
                            ),
                            backgroundColor: activeWeek.isLocked
                                ? Colors.orange
                                : Colors.green,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${activeWeek.startDate.day}/${activeWeek.startDate.month} - ${activeWeek.endDate.day}/${activeWeek.endDate.month}',
                        style: const TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 8),
                      if (activeWeek.isLocked)
                        const Text(
                          'Tahminler kilitlendi',
                          style: TextStyle(color: Colors.orange, fontSize: 12),
                        )
                      else
                        const Text(
                          'Tahminler açık',
                          style: TextStyle(color: Colors.green, fontSize: 12),
                        ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 20),

            // Maçlar
            const Text(
              'Bu Haftanın Maçları',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            if (matchProvider.matches.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Center(child: Text('Maç bulunamadı')),
                ),
              )
            else
              Column(
                children: matchProvider.matches
                    .map((match) => Consumer<_HomeScreenState>(
                          builder: (context, homeState, child) {
                            return homeState._buildPredictionInput(match);
                          },
                        ))
                    .toList(),
              ),
            const SizedBox(height: 20),

            // Anket
            const Text(
              'Bu Haftanın Anketi',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            if (pollProvider.polls.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Center(child: Text('Anket bulunamadı')),
                ),
              )
            else
              Column(
                children: pollProvider.polls
                    .map((poll) => _buildPollCard(poll, context))
                    .toList(),
              ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildPollCard(PollModel poll, BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final pollProvider = Provider.of<PollProvider>(context, listen: false);
    final user = authProvider.currentUser;
    final hasVoted = user != null && poll.hasUserVoted(user.id);
    final userVote = user != null ? poll.getUserVote(user.id) : null;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    poll.question,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: poll.isLocked ? Colors.orange : Colors.green,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    poll.isLocked ? 'Kilitli' : 'Aktif',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...poll.options.asMap().entries.map((entry) {
              final index = entry.key;
              final option = entry.value;
              final percentage = poll.getOptionPercentage(index);
              final isCorrect = poll.correctOptionIndex == index;
              final isUserVote = hasVoted && userVote == index;

              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            option,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: isCorrect || isUserVote
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: isCorrect
                                  ? Colors.green
                                  : isUserVote
                                      ? Colors.blue
                                      : Colors.black,
                            ),
                          ),
                        ),
                        if (poll.isCompleted)
                          Text(
                            '${percentage.toStringAsFixed(1)}%',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: isCorrect ? Colors.green : Colors.grey,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    if (poll.isCompleted)
                      LinearProgressIndicator(
                        value: percentage / 100,
                        backgroundColor: Colors.grey.shade200,
                        color: isCorrect ? Colors.green : Colors.blue,
                      ),
                    if (!poll.isLocked && !hasVoted)
                      ElevatedButton(
                        onPressed: () async {
                          if (user != null) {
                            final success = await pollProvider.voteInPoll(
                              pollId: poll.id,
                              userId: user.id,
                              optionIndex: index,
                            );
                            if (success && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Oyunuz kaydedildi!'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            }
                          }
                        },
                        child: const Text('Bu Seçeneği Oyla'),
                      ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 12),
            const Divider(color: Colors.grey),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${poll.votes.length} oy',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                Text(
                  'Bitiş: ${poll.endTime.day}/${poll.endTime.month}',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
