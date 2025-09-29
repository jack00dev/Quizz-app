import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quizz_app/models/answer.dart';
import 'package:quizz_app/models/option.dart';
import 'package:quizz_app/models/question.dart';
import 'package:quizz_app/models/phase.dart';
import 'package:quizz_app/models/theme.dart';
import 'package:quizz_app/pages/quizz/theme.dart';
import 'package:quizz_app/providers/answer.provider.dart';
import 'package:quizz_app/providers/option.provider.dart';
import 'package:quizz_app/providers/question.provider.dart';
import 'package:quizz_app/providers/theme.provider.dart';

class UserQuestionPage extends StatefulWidget {
  final String? themeId;
  const UserQuestionPage({super.key, this.themeId});

  @override
  State<UserQuestionPage> createState() => _UserQuestionPageState();
}

class _UserQuestionPageState extends State<UserQuestionPage> {
  int currentIndex = 0;
  int score = 0;
  Set<String> selectedOptionIds = {};
  List<AnswerModel> userAnswers = [];
  bool isLoading = true;
  String? userId;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    final questionProvider = Provider.of<QuestionProvider>(context, listen: false);
    final optionProvider = Provider.of<OptionProvider>(context, listen: false);
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);

    userId = "user_id_example"; // 👉 Remplace par ton vrai userId

    await Future.wait([
      questionProvider.fetchQuestions(),
      questionProvider.fetchPhases(),
      optionProvider.fetchOptions(),
      themeProvider.fetchAll(userId!),
    ]);

    setState(() => isLoading = false);
  }

  Future<void> _validateAnswer(QuestionModel question, PhaseModel phase, ThemeModel theme) async {
    if (selectedOptionIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez sélectionner au moins une réponse.")),
      );
      return;
    }

    final options = Provider.of<OptionProvider>(context, listen: false)
        .options
        .where((o) => o.questionId == question.id)
        .toList();

    final correctOptionIds = options.where((o) => o.isCorrect && o.id != null).map((o) => o.id!).toSet();

    final selectedCorrect = selectedOptionIds.where((id) => correctOptionIds.contains(id)).length;
    final selectedIncorrect = selectedOptionIds.length - selectedCorrect;
    final totalCorrect = correctOptionIds.length;

    double earnedPoints = 0;
    if (selectedCorrect > 0 && totalCorrect > 0) {
      final precisionRatio = selectedCorrect / (selectedCorrect + selectedIncorrect);
      final coverageRatio = selectedCorrect / totalCorrect;
      earnedPoints = phase.pointsPerQuestion * precisionRatio * coverageRatio;
    }

    score += earnedPoints.round();

    final answerProvider = Provider.of<AnswerProvider>(context, listen: false);
    for (final optionId in selectedOptionIds) {
      final answer = AnswerModel(
        id: '',
        userId: userId!,
        questionId: question.id!,
        optionId: optionId,
        themeId: question.themeId,
        phaseId: phase.id!,
        score: earnedPoints.round(),
        total: phase.pointsPerQuestion,
      );
      userAnswers.add(answer);
      await answerProvider.submitAnswer(answer);
    }

    setState(() => selectedOptionIds.clear());
    currentIndex++;

    final questionProvider = Provider.of<QuestionProvider>(context, listen: false);
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    final filteredQuestions = questionProvider.questions.where((q) => q.themeId == theme.id).toList();

    if (currentIndex >= filteredQuestions.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await themeProvider.lockTheme(theme.id!, score);

        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (_) => ScorePage(score: score, total: filteredQuestions.length * phase.pointsPerQuestion, userId: userId!),
            ),
          );
        }
      });
    }
  }

  Widget buildOptionTile(OptionModel option, bool isSingleAnswer) {
    final isSelected = selectedOptionIds.contains(option.id);

    return CheckboxListTile(
      value: isSelected,
      title: Text(option.text),
      onChanged: (bool? value) {
        setState(() {
          if (value == true) {
            if (isSingleAnswer) selectedOptionIds.clear();
            selectedOptionIds.add(option.id ?? '');
          } else {
            selectedOptionIds.remove(option.id);
          }
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const accentColor = Color(0xFF0215ED);

    return Scaffold(
      appBar: AppBar(
        title: const Text("🧠 Quiz"),
        backgroundColor: accentColor,
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Consumer3<QuestionProvider, OptionProvider, ThemeProvider>(
              builder: (context, questionProvider, optionProvider, themeProvider, child) {
                if (userId == null) return const Center(child: Text("Utilisateur non connecté."));

                final themeId = widget.themeId;
                final selectedTheme = questionProvider.themes.firstWhere(
                  (t) => t.id == themeId,
                  orElse: () => questionProvider.themes.first,
                );

                final phase = questionProvider.phases.firstWhere(
                  (p) => p.id == selectedTheme.phaseId,
                  orElse: () => PhaseModel(title: 'Phase inconnue', pointsPerQuestion: 1, niveau: 'débutant'),
                );

                final filteredQuestions = questionProvider.questions.where((q) => q.themeId == selectedTheme.id).toList();
                final options = optionProvider.options;

                if (filteredQuestions.isEmpty || options.isEmpty) {
                  return const Center(child: Text("Données indisponibles."));
                }

                if (currentIndex >= filteredQuestions.length) {
                  return const Center(child: Text("Fin du quiz..."));
                }

                final question = filteredQuestions[currentIndex];
                final questionOptions = options.where((o) => o.questionId == question.id).toList();
                final isSingleAnswer = questionOptions.where((o) => o.isCorrect).length == 1;

                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Thème : ${selectedTheme.title}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      Text("Question ${currentIndex + 1}/${filteredQuestions.length}", style: const TextStyle(fontSize: 16)),
                      const SizedBox(height: 16),
                      Card(
                        elevation: 3,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(question.content, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 12),
                              Text("Points : ${phase.pointsPerQuestion}", style: const TextStyle(color: Colors.grey)),
                              const SizedBox(height: 16),
                              ...questionOptions.map((option) => buildOptionTile(option, isSingleAnswer)),
                              const SizedBox(height: 16),
                              Align(
                                alignment: Alignment.centerRight,
                                child: ElevatedButton.icon(
                                  icon: const Icon(Icons.check),
                                  label: const Text("Valider"),
                                  style: ElevatedButton.styleFrom(backgroundColor: accentColor, foregroundColor: Colors.white),
                                  onPressed: selectedOptionIds.isEmpty ? null : () => _validateAnswer(question, phase, selectedTheme),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

/// Nouvelle page pour afficher le score
class ScorePage extends StatelessWidget {
  final int score;
  final int total;
  final String userId;

  const ScorePage({super.key, required this.score, required this.total, required this.userId});

  @override
  Widget build(BuildContext context) {
    const accentColor = Color(0xFF0215ED);

    return Scaffold(
      appBar: AppBar(
        title: const Text("🎯 Résultat"),
        backgroundColor: accentColor,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Card(
          elevation: 4,
          margin: const EdgeInsets.all(24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text("Votre Score", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Text("$score / $total", style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: accentColor)),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  icon: const Icon(Icons.home),
                  label: const Text("Retour aux thèmes"),
                  style: ElevatedButton.styleFrom(backgroundColor: accentColor, foregroundColor: Colors.white),
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => UserThemePage(userId: userId)),
                    );
                  },
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
