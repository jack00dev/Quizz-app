import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quizz_app/models/option.dart';
import 'package:quizz_app/models/phase.dart';
import 'package:quizz_app/models/question.dart';
import 'package:quizz_app/models/theme.dart';
import 'package:quizz_app/providers/answer.provider.dart';
import 'package:quizz_app/providers/option.provider.dart';
import 'package:quizz_app/providers/question.provider.dart';

class UserAnswerHistoryPage extends StatelessWidget {
  final String userId;

  const UserAnswerHistoryPage({super.key, required this.userId});

  @override
  Widget build(BuildContext context) {
    const accentColor = Color(0xFF0215ED);

    return Scaffold(
      appBar: AppBar(
        title: const Text("📋 Historique des quiz"),
        backgroundColor: accentColor,
        foregroundColor: Colors.white,
      ),
      body: Consumer3<AnswerProvider, QuestionProvider, OptionProvider>(
        builder: (context, answerProvider, questionProvider, optionProvider, child) {
          final answers = answerProvider.getAnswersByUser(userId);
          final questions = questionProvider.questions;
          final options = optionProvider.options;
          final themes = questionProvider.themes;
          final phases = questionProvider.phases;

          if (answers.isEmpty) {
            return const Center(child: Text("Aucune réponse enregistrée."));
          }

          // Regrouper les réponses par thème
          final Map<String, List<Map<String, dynamic>>> answersByTheme = {};
          for (var answer in answers) {
            final question = questions.firstWhere(
              (q) => q.id == answer.questionId,
              orElse: () => QuestionModel(
                  content: '', themeId: '', points: 0, options: [], correctAnswers: []),
            );
            final theme = themes.firstWhere(
              (t) => t.id == question.themeId,
              orElse: () => ThemeModel(title: 'Thème inconnu', phaseId: '', id: ''),
            );

            final fallbackQuestionId = question.id ?? '';
            final option = options.firstWhere(
              (o) => o.id == answer.optionId,
              orElse: () =>
                  OptionModel(text: 'Option inconnue', isCorrect: false, questionId: fallbackQuestionId),
            );

            answersByTheme.putIfAbsent(theme.id, () => []).add({
              'question': question,
              'option': option,
            });
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text("🧠 Historique des tentatives",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              ...answersByTheme.entries.map((entry) {
                final themeId = entry.key;
                final themeAnswers = entry.value;
                final theme = themes.firstWhere((t) => t.id == themeId);
                final phase = phases.firstWhere(
                  (p) => p.id == theme.phaseId,
                  orElse: () => PhaseModel(title: 'Phase inconnue', pointsPerQuestion: 1, niveau: 'débutant'),
                );

                int score = 0;
                int maxScore = 0;

                // Regrouper les réponses par question
                final Map<String, List<Map<String, dynamic>>> groupedByQuestion = {};
                for (var item in themeAnswers) {
                  final question = item['question'] as QuestionModel;
                  final questionId = question.id ?? '';
                  groupedByQuestion.putIfAbsent(questionId, () => []).add(item);
                }

                final questionCards = groupedByQuestion.entries.map((group) {
                  final questionId = group.key;
                  final question = questions.firstWhere((q) => q.id == questionId);
                  final responses = group.value;

                  final correctOptionIds = options
                      .where((o) => o.questionId == questionId && o.isCorrect && o.id != null)
                      .map((o) => o.id!)
                      .toSet();

                  final selectedOptions = responses.map((r) => r['option'] as OptionModel).toList();
                  final selectedCorrect = selectedOptions.where((o) => correctOptionIds.contains(o.id)).length;
                  final selectedIncorrect = selectedOptions.length - selectedCorrect;
                  final totalCorrect = correctOptionIds.length;

                  double earnedPoints = 0;
                  if (selectedCorrect > 0 && totalCorrect > 0) {
                    final precisionRatio = selectedCorrect / (selectedCorrect + selectedIncorrect);
                    final coverageRatio = selectedCorrect / totalCorrect;
                    earnedPoints = phase.pointsPerQuestion * precisionRatio * coverageRatio;
                  }

                  score += earnedPoints.round();
                  maxScore += phase.pointsPerQuestion;

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("❓ ${question.content}", style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      ...selectedOptions.map((option) {
                        final isCorrect = correctOptionIds.contains(option.id);
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Icon(isCorrect ? Icons.check : Icons.close,
                                  color: isCorrect ? Colors.green : Colors.red),
                              const SizedBox(width: 8),
                              Expanded(child: Text(option.text)),
                            ],
                          ),
                        );
                      }),
                      const SizedBox(height: 8),
                      Text("Points obtenus : ${earnedPoints.round()} / ${phase.pointsPerQuestion}",
                          style: const TextStyle(color: Colors.grey)),
                      const Divider(),
                    ],
                  );
                }).toList();

                final percentage = maxScore > 0 ? (score / maxScore * 100).toStringAsFixed(1) : '0';

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  elevation: 3,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Thème : ${theme.title}", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        Text("Score : $score / $maxScore ($percentage%)", style: const TextStyle(fontSize: 16)),
                        const SizedBox(height: 12),
                        ...questionCards,
                      ],
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}
