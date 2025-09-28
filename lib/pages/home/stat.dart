import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quizz_app/models/phase.dart';
import 'package:quizz_app/models/theme.dart';
import 'package:quizz_app/models/answer.dart';
import 'package:quizz_app/providers/stat.provider.dart';

class StatPage extends StatelessWidget {
  final String userId;
  const StatPage({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    final accentColor = const Color(0xFF6C63FF);
    final secondaryColor = const Color(0xFF05BFDB);

    return Scaffold(
      backgroundColor: accentColor,
      body: SafeArea(
        child: Consumer<StatProvider>(
          builder: (context, provider, child) {
            final phases = provider.phases;
            final themes = provider.themes;
            final answers = provider.answers.where((a) => a.userId == userId).toList();

            final visitedPhaseIds = answers.map((a) => a.phaseId).toSet();
            final visitedThemeIds = answers.map((a) => a.themeId).toSet();

            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text("📊 Tes statistiques", style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                )),
                const SizedBox(height: 10),
                _infoCard("Total de phases", "${phases.length}", Icons.layers),
                _infoCard("Phases visitées", "${visitedPhaseIds.length}", Icons.check_circle_outline),
                const SizedBox(height: 20),

                ...phases.map((phase) {
                  final phaseThemes = themes.where((t) => t.phaseId == phase.id).toList();
                  final visitedThemes = phaseThemes.where((t) => visitedThemeIds.contains(t.id)).toList();

                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ExpansionTile(
                      title: Text("📘 ${phase.title}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      subtitle: Text("${visitedThemes.length}/${phaseThemes.length} thèmes visités", style: const TextStyle(color: Colors.white70)),
                      children: phaseThemes.map((theme) {
                        final themeAnswers = answers.where((a) => a.themeId == theme.id).toList();
                        final maxScore = themeAnswers.isEmpty ? 0 : themeAnswers.map((a) => a.score).reduce((a, b) => a > b ? a : b);
                        final totalMax = themeAnswers.isEmpty ? 0 : themeAnswers.map((a) => a.total).reduce((a, b) => a > b ? a : b);
                        final progress = totalMax == 0 ? 0.0 : maxScore / totalMax;

                        return ListTile(
                          title: Text("🎯 ${theme.title}", style: const TextStyle(color: Colors.white)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Score max : $maxScore / $totalMax", style: const TextStyle(color: Colors.white70)),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  value: progress,
                                  backgroundColor: Colors.white24,
                                  color: secondaryColor,
                                  minHeight: 8,
                                ),
                              ),
                            ],
                          ),
                          trailing: visitedThemeIds.contains(theme.id)
                              ? const Icon(Icons.verified, color: Colors.greenAccent)
                              : const Icon(Icons.radio_button_unchecked, color: Colors.grey),
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: Text("Thème ${theme.title}"),
                                content: Text("Score le plus élevé : $maxScore / $totalMax"),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text("Fermer"),
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      }).toList(),
                    ),
                  );
                }),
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
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}