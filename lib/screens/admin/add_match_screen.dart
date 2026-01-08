import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/match_provider.dart';
import '../../providers/week_provider.dart';
import '../../services/firestore_service.dart';
import '../../models/match_model.dart';

class AddMatchScreen extends StatefulWidget {
  const AddMatchScreen({super.key});

  @override
  State<AddMatchScreen> createState() => _AddMatchScreenState();
}

class _AddMatchScreenState extends State<AddMatchScreen> {
  final _formKey = GlobalKey<FormState>();
  final FirestoreService _firestoreService = FirestoreService();
  final TextEditingController _teamHomeController = TextEditingController();
  final TextEditingController _teamAwayController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  Future<void> _addMatch() async {
    if (_formKey.currentState!.validate()) {
      final weekProvider = Provider.of<WeekProvider>(context, listen: false);
      final matchProvider = Provider.of<MatchProvider>(context, listen: false);

      if (weekProvider.activeWeek == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Önce aktif bir hafta başlatın'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      final activeWeek = weekProvider.activeWeek!;
      final matchDateTime = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _selectedTime.hour,
        _selectedTime.minute,
      );

      final match = MatchModel(
        id: _firestoreService.generateId(),
        teamHome: _teamHomeController.text.trim(),
        teamAway: _teamAwayController.text.trim(),
        matchTime: matchDateTime,
        weekId: activeWeek.id,
        weekNumber: activeWeek.weekNumber,
      );

      final success = await matchProvider.addMatch(match);
      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Maç başarıyla eklendi'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(matchProvider.errorMessage ?? 'Maç eklenemedi'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Maç Ekle'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Ev sahibi takım
              TextFormField(
                controller: _teamHomeController,
                decoration: const InputDecoration(
                  labelText: 'Ev Sahibi Takım',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.home),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Lütfen takım adı girin';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Deplasman takımı
              TextFormField(
                controller: _teamAwayController,
                decoration: const InputDecoration(
                  labelText: 'Deplasman Takımı',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.airplane_ticket),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Lütfen takım adı girin';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Tarih seçimi
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Maç Tarihi',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: const Icon(Icons.calendar_today),
                              label: Text(
                                DateFormat('dd/MM/yyyy').format(_selectedDate),
                              ),
                              onPressed: _selectDate,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: const Icon(Icons.access_time),
                              label: Text(_selectedTime.format(context)),
                              onPressed: _selectTime,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Seçilen: ${DateFormat('dd/MM/yyyy').format(_selectedDate)} ${_selectedTime.format(context)}',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Hafta bilgisi
              Consumer<WeekProvider>(
                builder: (context, weekProvider, child) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Hafta Bilgisi',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          if (weekProvider.activeWeek != null)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${weekProvider.activeWeek!.weekNumber}. Hafta',
                                  style: const TextStyle(fontSize: 18),
                                ),
                                Text(
                                  'Başlangıç: ${DateFormat('dd/MM/yyyy').format(weekProvider.activeWeek!.startDate)}',
                                  style: const TextStyle(color: Colors.grey),
                                ),
                                Text(
                                  'Bitiş: ${DateFormat('dd/MM/yyyy').format(weekProvider.activeWeek!.endDate)}',
                                  style: const TextStyle(color: Colors.grey),
                                ),
                              ],
                            )
                          else
                            const Text(
                              'Aktif hafta bulunamadı',
                              style: TextStyle(color: Colors.red),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 30),

              // Kaydet butonu
              ElevatedButton(
                onPressed: _addMatch,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.deepPurple,
                ),
                child: const Text(
                  'Maçı Ekle',
                  style: TextStyle(fontSize: 18),
                ),
              ),
              const SizedBox(height: 10),

              // İptal butonu
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('İptal'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _teamHomeController.dispose();
    _teamAwayController.dispose();
    super.dispose();
  }
}
