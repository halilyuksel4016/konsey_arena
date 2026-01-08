import 'package:flutter/material.dart';
import '../models/poll_model.dart';

class PollCard extends StatelessWidget {
  final PollModel poll;
  final VoidCallback? onVote;
  final String? userId;

  const PollCard({
    super.key,
    required this.poll,
    this.onVote,
    this.userId,
  });

  @override
  Widget build(BuildContext context) {
    final hasVoted = userId != null && poll.hasUserVoted(userId!);
    final userVote = userId != null ? poll.getUserVote(userId!) : null;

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
