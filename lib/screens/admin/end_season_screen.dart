import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/season_provider.dart';
import '../../providers/week_provider.dart';
import '../../services/firestore_service.dart';
import '../../models/season_model.dart';

class EndSeasonScreen extends StatefulWidget {
  const EndSeasonScreen({super.key});

  @override
  State<EndSeasonScreen> createState() => _EndSeasonScreenState();
}

class _EndSeasonScreenState extends State<EndSeasonScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final TextEditingController _seasonNameController = TextEditingController();
  final TextEditingController _totalWeeksController =
      TextEditingController(text: '34');
  bool _isCreatingNewSeason = false;
  bool _isEndingSeason = false;

  Future<void> _endCurrentSeason() async {
    final seasonProvider = Provider.of<SeasonProvider>(context, listen: false);
    final weekProvider = Provider.of<WeekProvider>(context, listen: false);

    if (seasonProvider.currentSeason == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Aktif sezon bulunamadı'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isEndingSeason = true);

    try {
      // Mevcut sezonu bitir
      await seasonProvider.endSeason(seasonProvider.currentSeason!.id);

      // Aktif haftayı temizle
      weekProvider.activeWeek != null;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sezon başarıyla tamamlandı'),
            backgroundColor: Colors.green,
          ),
        );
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
      setState(() => _isEndingSeason = false);
    }
  }

  Future<void> _createNewSeason() async {
    final seasonProvider = Provider.of<SeasonProvider>(context, listen: false);

    if (_seasonNameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen sezon adını girin'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final totalWeeks = int.tryParse(_totalWeeksController.text);
    if (totalWeeks == null || totalWeeks <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen geçerli hafta sayısı girin'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isCreatingNewSeason = true);

    try {
      final newSeason = SeasonModel(
        id: _firestoreService.generateId(),
        name: _seasonNameController.text.trim(),
        startDate: DateTime.now(),
        totalWeeks: totalWeeks,
        isActive: true,
      );

      await seasonProvider.createSeason(newSeason);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Yeni sezon başlatıldı'),
            backgroundColor: Colors.green,
          ),
        );
      }
      _seasonNameController.clear();
      _totalWeeksController.text = '34';
      setState(() => _isCreatingNewSeason = false);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hata: $e'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() => _isCreatingNewSeason = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final seasonProvider = Provider.of<SeasonProvider>(context);
    final weekProvider = Provider.of<WeekProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sezon Yönetimi'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Mevcut sezon bilgisi
            if (seasonProvider.currentSeason != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Mevcut Sezon',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Card(
                    color: Colors.green.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                seasonProvider.currentSeason!.name,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Chip(
                                label: Text(
                                  'Aktif',
                                  style: TextStyle(color: Colors.white),
                                ),
                                backgroundColor: Colors.green,
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          _buildSeasonInfo(
                            label: 'Başlangıç Tarihi',
                            value:
                                '${seasonProvider.currentSeason!.startDate.day}/'
                                '${seasonProvider.currentSeason!.startDate.month}/'
                                '${seasonProvider.currentSeason!.startDate.year}',
                          ),
                          _buildSeasonInfo(
                            label: 'Toplam Hafta',
                            value: seasonProvider.currentSeason!.totalWeeks
                                .toString(),
                          ),
                          _buildSeasonInfo(
                            label: 'Aktif Hafta',
                            value: weekProvider.activeWeek != null
                                ? '${weekProvider.activeWeek!.weekNumber}. Hafta'
                                : 'Yok',
                          ),
                          const SizedBox(height: 20),
                          if (_isEndingSeason)
                            const Center(child: CircularProgressIndicator())
                          else
                            ElevatedButton.icon(
                              icon: const Icon(Icons.flag),
                              label: const Text('Sezonu Bitir'),
                              onPressed: _endCurrentSeason,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                                minimumSize: const Size(double.infinity, 50),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),

            // Yeni sezon oluşturma
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Yeni Sezon Başlat',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _seasonNameController,
                      decoration: const InputDecoration(
                        labelText: 'Sezon Adı',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.holiday_village),
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _totalWeeksController,
                      decoration: const InputDecoration(
                        labelText: 'Toplam Hafta Sayısı',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.calendar_today),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Önerilen hafta sayıları:',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: [34, 38, 42, 52].map((weeks) {
                        return InputChip(
                          label: Text('$weeks Hafta'),
                          onPressed: () {
                            setState(() {
                              _totalWeeksController.text = weeks.toString();
                            });
                          },
                          selected:
                              _totalWeeksController.text == weeks.toString(),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 30),
                    if (_isCreatingNewSeason)
                      const Center(child: CircularProgressIndicator())
                    else
                      ElevatedButton.icon(
                        icon: const Icon(Icons.add_circle),
                        label: const Text('Yeni Sezonu Başlat'),
                        onPressed: _createNewSeason,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple,
                          minimumSize: const Size(double.infinity, 50),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Geçmiş sezonlar
            if (seasonProvider.seasons.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Geçmiş Sezonlar',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...seasonProvider.seasons
                      .where((season) => !season.isActive)
                      .map((season) => _buildPastSeasonCard(season)),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeasonInfo({required String label, required String value}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildPastSeasonCard(SeasonModel season) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  season.name,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Chip(
                  label: Text(
                    'Tamamlandı',
                    style: TextStyle(color: Colors.white),
                  ),
                  backgroundColor: Colors.grey,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${season.startDate.day}/${season.startDate.month}/${season.startDate.year} - '
              '${season.endDate?.day ?? '-'}/${season.endDate?.month ?? '-'}/${season.endDate?.year ?? '-'}',
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 4),
            Text(
              '${season.totalWeeks} Hafta',
              style: const TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _seasonNameController.dispose();
    _totalWeeksController.dispose();
    super.dispose();
  }
}
