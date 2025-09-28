import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quizz_app/models/answer.dart';
import 'package:quizz_app/models/option.dart';
import 'package:quizz_app/models/question.dart';
import 'package:quizz_app/models/phase.dart';
import 'package:quizz_app/models/theme.dart';
import 'package:quizz_app/pages/quizz/answer.history.dart';
import 'package:quizz_app/providers/answer.provider.dart';
import 'package:quizz_app/providers/option.provider.dart';
import 'package:quizz_app/providers/question.provider.dart';
import 'package:quizz_app/providers/user.provider.dart';

// ... imports inchangés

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
    final questionProvider = Provider.of<QuestionProvider>(
      context,
      listen: false,
    );
    final optionProvider = Provider.of<OptionProvider>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    userId = userProvider.user?.id;

    await Future.wait([
      questionProvider.fetchQuestions(),
      questionProvider.fetchThemes(),
      questionProvider.fetchPhases(),
      optionProvider.fetchOptions(),
    ]);

    setState(() => isLoading = false);
  }

  Future<void> _validateAnswer(QuestionModel question, PhaseModel phase) async {
    if (selectedOptionIds.isEmpty) {
      _showSnackBar("Veuillez sélectionner au moins une réponse.");
      return;
    }

    if (userId == null || question.id == null) {
      _showSnackBar("Erreur : identifiants manquants.");
      return;
    }

    final options = Provider.of<OptionProvider>(
      context,
      listen: false,
    ).options.where((o) => o.questionId == question.id).toList();

    final correctOptionIds = options
        .where((o) => o.isCorrect && o.id != null)
        .map((o) => o.id!)
        .toSet();

    final questionProvider = Provider.of<QuestionProvider>(
      context,
      listen: false,
    );
    final totalQuestions = questionProvider.questions
        .where((q) => q.themeId == question.themeId)
        .length;

    final totalPoints = totalQuestions * phase.pointsPerQuestion;

    // Calcul proportionnel du score
    final selectedCorrect = selectedOptionIds
        .where((id) => correctOptionIds.contains(id))
        .length;
    final selectedIncorrect = selectedOptionIds.length - selectedCorrect;
    final totalCorrect = correctOptionIds.length;

    double earnedPoints = 0;
    if (selectedCorrect > 0 && totalCorrect > 0) {
      final precisionRatio =
          selectedCorrect / (selectedCorrect + selectedIncorrect);
      final coverageRatio = selectedCorrect / totalCorrect;
      earnedPoints = phase.pointsPerQuestion * precisionRatio * coverageRatio;
    }

    score += earnedPoints.round();

    final answerProvider = Provider.of<AnswerProvider>(context, listen: false);
    try {
      for (final optionId in selectedOptionIds) {
        final answer = AnswerModel(
          userId: userId!,
          questionId: question.id!,
          optionId: optionId, themeId: '', phaseId: '', score: 0, total: 0, id: '',
        );
        userAnswers.add(answer);
        await answerProvider.submitAnswer(answer);
      }
    } catch (e) {
      _showSnackBar("Erreur lors de l'envoi des réponses : $e");
    }

    setState(() {
      selectedOptionIds.clear();
      currentIndex++; // auto-incrémentation
    });
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Widget buildOptionTile(OptionModel option, bool isSingleAnswer) {
    final isSelected = selectedOptionIds.contains(option.id);

    return CheckboxListTile(
      value: isSelected,
      title: Text(option.text),
      onChanged: (bool? value) {
        setState(() {
          if (value == true) {
            if (isSingleAnswer) {
              selectedOptionIds.clear(); // désélectionner les autres
            }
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
          : Consumer2<QuestionProvider, OptionProvider>(
              builder: (context, questionProvider, optionProvider, child) {
                if (userId == null)
                  return const Center(child: Text("Utilisateur non connecté."));

                final themeId = widget.themeId;
                final selectedTheme = questionProvider.themes.firstWhere(
                  (t) => t.id == themeId,
                  orElse: () => questionProvider.themes.first,
                );

                final phase = questionProvider.phases.firstWhere(
                  (p) => p.id == selectedTheme.phaseId,
                  orElse: () => PhaseModel(
                    title: 'Phase inconnue',
                    pointsPerQuestion: 1,
                    niveau: 'débutant',
                  ),
                );

                final filteredQuestions = questionProvider.questions
                    .where((q) => q.themeId == selectedTheme.id)
                    .toList();

                final options = optionProvider.options;

                if (filteredQuestions.isEmpty || options.isEmpty) {
                  return const Center(child: Text("Données indisponibles."));
                }

                if (currentIndex >= filteredQuestions.length) {
                  final totalPoints =
                      filteredQuestions.length * phase.pointsPerQuestion;
                  return _buildResultView(
                    filteredQuestions,
                    options,
                    totalPoints,
                  );
                }

                final question = filteredQuestions[currentIndex];
                final questionOptions = options
                    .where((o) => o.questionId == question.id)
                    .toList();

                return _buildQuestionView(
                  selectedTheme,
                  question,
                  questionOptions,
                  phase,
                  accentColor,
                  filteredQuestions.length,
                );
              },
            ),
    );
  }

  Widget _buildResultView(
    List<QuestionModel> questions,
    List<OptionModel> options,
    int totalPoints,
  ) {
    final groupedAnswers = <String, List<AnswerModel>>{};
    for (var answer in userAnswers) {
      groupedAnswers.putIfAbsent(answer.questionId, () => []).add(answer);
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Icon(Icons.check_circle_outline, size: 64, color: Colors.green),
        const SizedBox(height: 16),
        Text(
          "🎉 Quiz terminé !",
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        Text("Score obtenu : $score / $totalPoints"),
        const SizedBox(height: 16),
        const Text(
          "📋 Vos réponses :",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),

        ...groupedAnswers.entries.map((entry) {
          final question = questions.firstWhere((q) => q.id == entry.key);
          final selectedOptions = entry.value.map((a) {
            return options.firstWhere(
              (o) => o.id == a.optionId,
              orElse: () => OptionModel(
                text: 'Réponse inconnue',
                isCorrect: false,
                questionId: a.questionId,
              ),
            );
          }).toList();

          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    question.content,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ...selectedOptions.map(
                    (option) => Row(
                      children: [
                        Icon(
                          option.isCorrect ? Icons.check : Icons.close,
                          color: option.isCorrect ? Colors.green : Colors.red,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(child: Text(option.text)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }),

        ElevatedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => UserAnswerHistoryPage(userId: userId!),
              ),
            );
          },
          child: const Text("Voir mes réponses"),
        ),
      ],
    );
  }

  Widget _buildQuestionView(
    ThemeModel selectedTheme,
    QuestionModel question,
    List<OptionModel> questionOptions,
    PhaseModel phase,
    Color accentColor,
    int totalQuestions,
  ) {
    final isSingleAnswer =
        questionOptions.where((o) => o.isCorrect).length == 1;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Thème : ${selectedTheme.title}",
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Text(
            "Question ${currentIndex + 1}/$totalQuestions",
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    question.content,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "Points : ${phase.pointsPerQuestion}",
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  ...questionOptions.map(
                    (option) => buildOptionTile(option, isSingleAnswer),
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.check),
                      label: const Text("Valider"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accentColor,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: selectedOptionIds.isEmpty
                          ? null
                          : () => _validateAnswer(question, phase),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
