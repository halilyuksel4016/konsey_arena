import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/poll_provider.dart';
import '../../providers/week_provider.dart';

class PollScreen extends StatefulWidget {
  const PollScreen({super.key});

  @override
  State<PollScreen> createState() => _PollScreenState();
}

class _PollScreenState extends State<PollScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPolls();
    });
  }

  Future<void> _loadPolls() async {
    final weekProvider = Provider.of<WeekProvider>(context, listen: false);
    final pollProvider = Provider.of<PollProvider>(context, listen: false);

    await weekProvider.loadActiveSeasonAndWeek();
    if (weekProvider.activeWeek != null) {
      pollProvider.loadActivePolls(weekProvider.activeWeek!.id);
    }
  }

  Widget _buildPollCard(dynamic poll) {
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
                              fontWeight: isCorrect
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: isCorrect ? Colors.green : Colors.black,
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
                  ],
                ),
              );
            }).toList(),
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

  @override
  Widget build(BuildContext context) {
    final pollProvider = Provider.of<PollProvider>(context);
    final weekProvider = Provider.of<WeekProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Anketler'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadPolls,
          ),
        ],
      ),
      body: pollProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : weekProvider.activeWeek == null
              ? const Center(child: Text('Aktif hafta bulunamadı'))
              : pollProvider.polls.isEmpty
                  ? const Center(child: Text('Anket bulunamadı'))
                  : RefreshIndicator(
                      onRefresh: _loadPolls,
                      child: ListView(
                        padding: const EdgeInsets.all(16.0),
                        children: [
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${weekProvider.activeWeek!.weekNumber}. Hafta Anketleri',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Toplam ${pollProvider.polls.length} anket',
                                    style: const TextStyle(color: Colors.grey),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          ...pollProvider.polls
                              .map((poll) => _buildPollCard(poll)),
                        ],
                      ),
                    ),
    );
  }
}
