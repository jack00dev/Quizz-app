import 'package:flutter/material.dart';

class RankPage extends StatelessWidget {
  const RankPage({super.key});

  final List<Map<String, dynamic>> mockRanking = const [
    {"name": "Alice", "score": 980, "rank": 1},
    {"name": "Bob", "score": 850, "rank": 2},
    {"name": "Charlie", "score": 790, "rank": 3},
    {"name": "Diana", "score": 720, "rank": 4},
    {"name": "Ethan", "score": 690, "rank": 5},
  ];

  @override
  Widget build(BuildContext context) {
    final accentColor = const Color(0xFF0047AB);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Classement"),
        backgroundColor: accentColor,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        itemCount: mockRanking.length,
        itemBuilder: (context, index) {
          final user = mockRanking[index];
          final isTopThree = user['rank'] <= 3;

          return Card(
            elevation: isTopThree ? 6 : 2,
            margin: const EdgeInsets.symmetric(vertical: 8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: isTopThree ? accentColor : Colors.grey.shade300,
                child: Text(
                  user['rank'].toString(),
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
              title: Text(
                user['name'],
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text("Score : ${user['score']}"),
              trailing: Icon(
                Icons.emoji_events,
                color: isTopThree ? Colors.amber : Colors.grey,
              ),
            ),
          );
        },
      ),
    );
  }
}