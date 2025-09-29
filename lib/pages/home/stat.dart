import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quizz_app/providers/stat.provider.dart';

class StatPage extends StatefulWidget {
  final String userId;
  const StatPage({super.key, required this.userId});

  @override
  State<StatPage> createState() => _StatPageState();
}

class _StatPageState extends State<StatPage> {
  final Color accentColor = const Color(0xFF6C63FF);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<StatProvider>(context, listen: false).fetchUserStats(widget.userId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: accentColor,
      body: SafeArea(
        child: Consumer<StatProvider>(
          builder: (context, provider, child) {
            if (provider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            final phases = provider.phases;
            final themes = provider.themes;
            final totalScore = provider.totalScore;
            final totalQuestions = provider.totalQuestions;

            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  "📊 Statistiques utilisateur",
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 16),

                _infoCard("Score total obtenu", "$totalScore / $totalQuestions", Icons.emoji_events),
                _infoCard("Nombre total de phases", "${phases.length}", Icons.layers),

                const SizedBox(height: 24),
                Text(
                  "🧮 Points cumulés par phase",
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 12),

                ...phases.map((phase) {
                  final phaseThemes = themes.where((t) => t.phaseId == phase.id).toList();
                  final phaseProgress = provider.getPhaseProgress(phase.id ?? '');
                  final phaseScore = phaseProgress['score']?.toInt() ?? 0;

                  return Container(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.bolt, color: Colors.white70),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                phase.title,
                                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                              ),
                            ),
                            Text(
                              "$phaseScore pts",
                              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ...phaseThemes.map((theme) {
                          final themeScore = provider.getMaxScoreForTheme(theme.id ?? '');
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                const Icon(Icons.arrow_right, color: Colors.white54),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    theme.title,
                                    style: const TextStyle(color: Colors.white70),
                                  ),
                                ),
                                Text(
                                  "$themeScore pts",
                                  style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w500),
                                ),
                              ],
                            ),
                          );
                        }),
                      ],
                    ),
                  );
                }).toList(),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _infoCard(String label, String value, IconData icon) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white70),
          const SizedBox(width: 12),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 16)),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
