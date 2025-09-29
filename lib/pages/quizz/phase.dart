import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quizz_app/pages/quizz/theme.dart';
import 'package:quizz_app/providers/question.provider.dart';

class UserPhasePage extends StatefulWidget {
  const UserPhasePage({super.key});

  @override
  State<UserPhasePage> createState() => _UserPhasePageState();
}

class _UserPhasePageState extends State<UserPhasePage> {
  @override
  void initState() {
    super.initState();
    final provider = Provider.of<QuestionProvider>(context, listen: false);
    provider.fetchPhases();
    provider.fetchThemes();
    provider.fetchQuestions();
  }

  @override
  Widget build(BuildContext context) {
    const accentColor = Color(0xFF0215ED);

    return Scaffold(
      appBar: AppBar(
        title: const Text("📚 Phases disponibles"),
        backgroundColor: accentColor,
        foregroundColor: Colors.white,
      ),
      body: Consumer<QuestionProvider>(
        builder: (context, provider, child) {
          final phases = provider.phases;

          if (phases.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(accentColor),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: phases.length,
            itemBuilder: (context, index) {
              final phase = phases[index];
              final phaseId = phase.id ?? '';

              // Récupère les thèmes liés à cette phase
              final themeIds = provider.themes
                  .where((t) => t.phaseId == phaseId)
                  .map((t) => t.id)
                  .toList();

              // Récupère les questions liées à ces thèmes
              final questions = provider.questions
                  .where((q) => themeIds.contains(q.themeId))
                  .toList();

              final questionCount = questions.length;
              final totalPoints = questionCount * phase.pointsPerQuestion;

              final difficultyColor = _getDifficultyColor(phase.niveau);
              final difficultyIcon = _getDifficultyIcon(phase.niveau);

              return Card(
                elevation: 4,
                margin: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: difficultyColor.withOpacity(0.2),
                            child: Icon(difficultyIcon, color: difficultyColor),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              phase.title,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (phase.description != null && phase.description!.isNotEmpty)
                        Text(
                          phase.description!,
                          style: const TextStyle(color: Colors.grey),
                        ),
                      const SizedBox(height: 8),
                      Text("Niveau : ${phase.niveau}", style: TextStyle(color: difficultyColor)),
                      Text("Questions : $questionCount"),
                      Text("Points totaux : $totalPoints"),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerRight,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.play_arrow),
                          label: const Text("Commencer la phase"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: accentColor,
                            foregroundColor: Colors.white,
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => UserThemePage(phaseId: phaseId, userId: '',),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Color _getDifficultyColor(String niveau) {
    switch (niveau.toLowerCase()) {
      case 'débutant':
        return Colors.green;
      case 'intermédiaire':
        return Colors.orange;
      case 'avancé':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getDifficultyIcon(String niveau) {
    switch (niveau.toLowerCase()) {
      case 'débutant':
        return Icons.star_border;
      case 'intermédiaire':
        return Icons.star_half;
      case 'avancé':
        return Icons.star;
      default:
        return Icons.help_outline;
    }
  }
}