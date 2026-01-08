import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/week_provider.dart';
import '../../providers/match_provider.dart';
import '../../providers/poll_provider.dart';
import '../../services/firestore_service.dart';
import '../../models/week_model.dart';

class EndWeekScreen extends StatefulWidget {
  const EndWeekScreen({super.key});

  @override
  State<EndWeekScreen> createState() => _EndWeekScreenState();
}

class _EndWeekScreenState extends State<EndWeekScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  bool _isEnding = false;

  Future<void> _endWeek() async {
    final weekProvider = Provider.of<WeekProvider>(context, listen: false);
    final matchProvider = Provider.of<MatchProvider>(context, listen: false);
    final pollProvider = Provider.of<PollProvider>(context, listen: false);

    if (weekProvider.activeWeek == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Aktif hafta bulunamadı'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isEnding = true);

    try {
      // Haftayı tamamla
      await weekProvider.completeWeek();

      // Yeni hafta oluştur
      final activeWeek = weekProvider.activeWeek!;
      final newWeek = WeekModel(
        id: _firestoreService.generateId(),
        weekNumber: activeWeek.weekNumber + 1,
        startDate: activeWeek.endDate.add(const Duration(days: 1)),
        endDate: activeWeek.endDate.add(const Duration(days: 7)),
        seasonId: activeWeek.seasonId,
      );

      await weekProvider.startNewWeek(newWeek);

      // Maç ve anket listelerini temizle
      matchProvider.matches.clear();
      pollProvider.polls.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Hafta başarıyla tamamlandı'),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hata: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isEnding = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final weekProvider = Provider.of<WeekProvider>(context);
    final matchProvider = Provider.of<MatchProvider>(context);
    final pollProvider = Provider.of<PollProvider>(context);

    if (weekProvider.activeWeek == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Hafta Bitir')),
        body: const Center(
          child: Text('Aktif hafta bulunamadı'),
        ),
      );
    }

    final activeWeek = weekProvider.activeWeek!;
    final completedMatches =
        matchProvider.matches.where((match) => match.isCompleted).length;
    final totalMatches = matchProvider.matches.length;
    final completedPolls =
        pollProvider.polls.where((poll) => poll.isCompleted).length;
    final totalPolls = pollProvider.polls.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hafta Bitir'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Uyarı
            Card(
              color: Colors.orange.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    const Icon(Icons.warning, color: Colors.orange),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Dikkat!',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.orange,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Haftayı bitirdikten sonra geri dönüş yoktur. '
                            'Tüm işlemlerin tamamlandığından emin olun.',
                            style: TextStyle(color: Colors.orange),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Mevcut hafta bilgisi
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Mevcut Hafta',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ListTile(
                      leading: const Icon(Icons.calendar_today),
                      title: const Text('Hafta Numarası'),
                      trailing: Text(
                        '${activeWeek.weekNumber}. Hafta',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.date_range),
                      title: const Text('Başlangıç'),
                      trailing: Text(
                        '${activeWeek.startDate.day}/${activeWeek.startDate.month}/${activeWeek.startDate.year}',
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.date_range),
                      title: const Text('Bitiş'),
                      trailing: Text(
                        '${activeWeek.endDate.day}/${activeWeek.endDate.month}/${activeWeek.endDate.year}',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // İstatistikler
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Hafta İstatistikleri',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildStatRow(
                      label: 'Toplam Maç',
                      value: '$totalMatches maç',
                      color: Colors.blue,
                      progress: completedMatches / totalMatches,
                    ),
                    _buildStatRow(
                      label: 'Tamamlanan Maç',
                      value: '$completedMatches/$totalMatches',
                      color: Colors.green,
                      progress: completedMatches / totalMatches,
                    ),
                    _buildStatRow(
                      label: 'Toplam Anket',
                      value: '$totalPolls anket',
                      color: Colors.purple,
                      progress: completedPolls / totalPolls,
                    ),
                    _buildStatRow(
                      label: 'Tamamlanan Anket',
                      value: '$completedPolls/$totalPolls',
                      color: Colors.orange,
                      progress: completedPolls / totalPolls,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Kontrol listesi
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Kontrol Listesi',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildCheckItem(
                      label: 'Tüm maç sonuçları girildi',
                      isCompleted: completedMatches == totalMatches,
                    ),
                    _buildCheckItem(
                      label: 'Tüm anket sonuçları girildi',
                      isCompleted: completedPolls == totalPolls,
                    ),
                    _buildCheckItem(
                      label: 'Puanlar hesaplandı',
                      isCompleted: completedMatches == totalMatches,
                    ),
                    _buildCheckItem(
                      label: 'Kullanıcılara bildirim gönderildi',
                      isCompleted: true,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Yeni hafta bilgisi
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Yeni Hafta',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ListTile(
                      leading: const Icon(Icons.calendar_today),
                      title: const Text('Hafta Numarası'),
                      trailing: Text(
                        '${activeWeek.weekNumber + 1}. Hafta',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.date_range),
                      title: const Text('Başlangıç Tarihi'),
                      trailing: Text(
                        '${activeWeek.endDate.add(const Duration(days: 1)).day}/'
                        '${activeWeek.endDate.add(const Duration(days: 1)).month}/'
                        '${activeWeek.endDate.add(const Duration(days: 1)).year}',
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.date_range),
                      title: const Text('Bitiş Tarihi'),
                      trailing: Text(
                        '${activeWeek.endDate.add(const Duration(days: 7)).day}/'
                        '${activeWeek.endDate.add(const Duration(days: 7)).month}/'
                        '${activeWeek.endDate.add(const Duration(days: 7)).year}',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),

            // Butonlar
            if (_isEnding)
              const Center(child: CircularProgressIndicator())
            else
              Column(
                children: [
                  ElevatedButton(
                    onPressed: () {
                      if (completedMatches == totalMatches &&
                          completedPolls == totalPolls) {
                        _endWeek();
                      } else {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Eksik Sonuçlar'),
                            content: const Text(
                              'Tüm maç ve anket sonuçları girilmedi. '
                              'Yine de haftayı bitirmek istiyor musunuz?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('İptal'),
                              ),
                              ElevatedButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                  _endWeek();
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.orange,
                                ),
                                child: const Text('Evet, Bitir'),
                              ),
                            ],
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: Colors.deepPurple,
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    child: const Text(
                      'Haftayı Bitir ve Yeni Haftayı Başlat',
                      style: TextStyle(fontSize: 18),
                    ),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    child: const Text('İptal'),
                  ),
                ],
              ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow({
    required String label,
    required String value,
    required Color color,
    required double progress,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label),
              Text(
                value,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: progress.isNaN ? 0 : progress,
            backgroundColor: Colors.grey.shade200,
            color: color,
          ),
        ],
      ),
    );
  }

  Widget _buildCheckItem({
    required String label,
    required bool isCompleted,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(
            isCompleted ? Icons.check_circle : Icons.circle,
            color: isCompleted ? Colors.green : Colors.grey,
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(label)),
        ],
      ),
    );
  }
}
