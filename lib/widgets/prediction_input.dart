import 'package:flutter/material.dart';

class PredictionInput extends StatefulWidget {
  final String homeTeam;
  final String awayTeam;
  final Function(int homeScore, int awayScore) onPredictionSaved;
  final int? initialHomeScore;
  final int? initialAwayScore;

  const PredictionInput({
    super.key,
    required this.homeTeam,
    required this.awayTeam,
    required this.onPredictionSaved,
    this.initialHomeScore,
    this.initialAwayScore,
  });

  @override
  State<PredictionInput> createState() => _PredictionInputState();
}

class _PredictionInputState extends State<PredictionInput> {
  final TextEditingController _homeController = TextEditingController();
  final TextEditingController _awayController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.initialHomeScore != null) {
      _homeController.text = widget.initialHomeScore.toString();
    }
    if (widget.initialAwayScore != null) {
      _awayController.text = widget.initialAwayScore.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${widget.homeTeam} vs ${widget.awayTeam}',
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
                    controller: _homeController,
                    decoration: InputDecoration(
                      labelText: widget.homeTeam,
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
                    controller: _awayController,
                    decoration: InputDecoration(
                      labelText: widget.awayTeam,
                      border: const OutlineInputBorder(),
                      suffixText: 'skor',
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _savePrediction,
              child: const Text('Tahmini Kaydet'),
            ),
          ],
        ),
      ),
    );
  }

  void _savePrediction() {
    final homeScore = int.tryParse(_homeController.text);
    final awayScore = int.tryParse(_awayController.text);

    if (homeScore == null || awayScore == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen geçerli skorlar girin'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    widget.onPredictionSaved(homeScore, awayScore);
  }

  @override
  void dispose() {
    _homeController.dispose();
    _awayController.dispose();
    super.dispose();
  }
}
