import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/week_provider.dart';
import '../../providers/match_provider.dart';
import '../../providers/poll_provider.dart';
import '../../utils/admin_utils.dart';
import 'add_match_screen.dart';
import 'add_poll_screen.dart';
import 'enter_results_screen.dart';
import 'end_week_screen.dart';
import 'end_season_screen.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  bool _isAdmin = false;
  bool _checkingAdmin = true;

  @override
  void initState() {
    super.initState();
    _checkAdminStatus();
  }

  Future<void> _checkAdminStatus() async {
    final isAdmin = await AdminUtils.isUserAdmin();
    setState(() {
      _isAdmin = isAdmin;
      _checkingAdmin = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_checkingAdmin) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (!_isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Admin Paneli')),
        body: const Center(
          child: Text(
            'Bu sayfaya erişim izniniz yok',
            style: TextStyle(color: Colors.red, fontSize: 18),
          ),
        ),
      );
    }

    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Paneli'),
        backgroundColor: Colors.deepPurple,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hoşgeldin mesajı
            Card(
              color: Colors.deepPurple.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    const Icon(Icons.admin_panel_settings,
                        size: 40, color: Colors.deepPurple),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hoşgeldin, ${user?.username ?? "Admin"}!',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.deepPurple,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Admin panelinden haftalık işlemleri yönetebilirsiniz.',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Hızlı işlemler
            const Text(
              'Hızlı İşlemler',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              childAspectRatio: 1.5,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              children: [
                _buildAdminCard(
                  icon: Icons.add_circle,
                  label: 'Maç Ekle',
                  color: Colors.blue,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AddMatchScreen(),
                      ),
                    );
                  },
                ),
                _buildAdminCard(
                  icon: Icons.poll,
                  label: 'Anket Ekle',
                  color: Colors.green,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AddPollScreen(),
                      ),
                    );
                  },
                ),
                _buildAdminCard(
                  icon: Icons.score,
                  label: 'Sonuç Gir',
                  color: Colors.orange,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const EnterResultsScreen(),
                      ),
                    );
                  },
                ),
                _buildAdminCard(
                  icon: Icons.calendar_today,
                  label: 'Hafta Bitir',
                  color: Colors.purple,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const EndWeekScreen(),
                      ),
                    );
                  },
                ),
                _buildAdminCard(
                  icon: Icons.holiday_village,
                  label: 'Sezon Yönetimi',
                  color: Colors.red,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const EndSeasonScreen(),
                      ),
                    );
                  },
                ),
                _buildAdminCard(
                  icon: Icons.people,
                  label: 'Kullanıcılar',
                  color: Colors.teal,
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                            'Kullanıcı yönetimi sayfası yakında eklenecek'),
                      ),
                    );
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),

            // İstatistikler
            Consumer<WeekProvider>(
              builder: (context, weekProvider, child) {
                return Consumer<MatchProvider>(
                  builder: (context, matchProvider, child) {
                    return Consumer<PollProvider>(
                      builder: (context, pollProvider, child) {
                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Mevcut Durum',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                _buildStatItem(
                                  label: 'Aktif Hafta',
                                  value: weekProvider.activeWeek != null
                                      ? '${weekProvider.activeWeek!.weekNumber}. Hafta'
                                      : 'Yok',
                                  color: Colors.blue,
                                ),
                                _buildStatItem(
                                  label: 'Toplam Maç',
                                  value:
                                      matchProvider.matches.length.toString(),
                                  color: Colors.green,
                                ),
                                _buildStatItem(
                                  label: 'Tamamlanan Maç',
                                  value: matchProvider.matches
                                      .where((m) => m.isCompleted)
                                      .length
                                      .toString(),
                                  color: Colors.orange,
                                ),
                                _buildStatItem(
                                  label: 'Aktif Anket',
                                  value: pollProvider.polls
                                      .where((p) => !p.isCompleted)
                                      .length
                                      .toString(),
                                  color: Colors.purple,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 20),

            // Son işlemler
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Son İşlemler',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildRecentAction(
                      icon: Icons.add,
                      action: 'Yeni maç eklendi',
                      time: '2 saat önce',
                    ),
                    _buildRecentAction(
                      icon: Icons.poll,
                      action: 'Anket oylaması başladı',
                      time: '1 gün önce',
                    ),
                    _buildRecentAction(
                      icon: Icons.score,
                      action: 'Maç sonuçları girildi',
                      time: '3 gün önce',
                    ),
                    _buildRecentAction(
                      icon: Icons.calendar_today,
                      action: 'Yeni hafta başlatıldı',
                      time: '1 hafta önce',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildAdminCard({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withAlpha((255 * 0.2).toInt()),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 30),
              ),
              const SizedBox(height: 12),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required String label,
    required String value,
    required Color color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(label)),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentAction({
    required IconData icon,
    required String action,
    required String time,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(action),
                Text(
                  time,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
