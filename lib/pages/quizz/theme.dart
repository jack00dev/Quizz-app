import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quizz_app/pages/quizz/question.dart';
import 'package:quizz_app/providers/question.provider.dart';

class UserThemePage extends StatefulWidget {
  final String? phaseId;
  final String userId;

  const UserThemePage({super.key, this.phaseId, required this.userId});

  @override
  State<UserThemePage> createState() => _UserThemePageState();
}

class _UserThemePageState extends State<UserThemePage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  String? selectedPhaseId;

  @override
  void initState() {
    super.initState();
    selectedPhaseId = widget.phaseId;

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
    _controller.forward();

    // Charger les données utilisateur
    Future.microtask(() {
      final provider = Provider.of<QuestionProvider>(context, listen: false);
      provider.fetchAll(userId: widget.userId);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const accentColor = Color(0xFF0215ED);

    return Scaffold(
      appBar: AppBar(
        title: const Text('🎨 Thèmes de la Phase'),
        backgroundColor: accentColor,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Consumer<QuestionProvider>(
          builder: (context, provider, child) {
            final phases = provider.phases;
            final themes = provider.themes;
            final questions = provider.questions;
            final answers = provider.userAnswers;

            if (phases.isEmpty || selectedPhaseId == null || provider.isLoading) {
              return const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(accentColor),
                ),
              );
            }

            final selectedPhase = phases.firstWhere(
              (p) => p.id == selectedPhaseId,
              orElse: () => phases.first,
            );

            final filteredThemes =
                themes.where((t) => t.phaseId == selectedPhase.id).toList();

            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Phase : ${selectedPhase.title}",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView.builder(
                      itemCount: filteredThemes.length,
                      itemBuilder: (context, index) {
                        final theme = filteredThemes[index];

                        // Questions de ce thème
                        final themeQuestions = questions
                            .where((q) => q.themeId == theme.id)
                            .toList();

                        // Réponses de l’utilisateur pour ce thème
                        final answeredQuestions = answers
                            .where((a) => a.themeId == theme.id)
                            .toList();

                        // Déterminer si le thème est terminé (lock)
                        final isLocked = themeQuestions.isNotEmpty &&
                            answeredQuestions.length >= themeQuestions.length;

                        final questionCount = themeQuestions.length;
                        final totalPoints =
                            questionCount * selectedPhase.pointsPerQuestion;

                        return Card(
                          elevation: 3,
                          margin: const EdgeInsets.symmetric(vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            leading: CircleAvatar(
                              backgroundColor: isLocked
                                  ? Colors.redAccent.withOpacity(0.2)
                                  : accentColor.withOpacity(0.1),
                              child: Icon(
                                isLocked
                                    ? Icons.lock
                                    : Icons.category_outlined,
                                color: isLocked ? Colors.redAccent : accentColor,
                              ),
                            ),
                            title: Text(
                              theme.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              "Questions : $questionCount • Points : $totalPoints",
                            ),
                            trailing: Icon(
                              isLocked ? Icons.lock : Icons.arrow_forward_ios,
                              color: isLocked ? Colors.redAccent : Colors.grey,
                              size: 18,
                            ),
                            onTap: isLocked
                                ? () {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content:
                                            Text("Ce quiz est déjà terminé."),
                                      ),
                                    );
                                  }
                                : () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => UserQuestionPage(
                                          themeId: theme.id,
                                        ),
                                      ),
                                    ).then((_) async {
                                      // Recharger les données après retour
                                      await provider
                                          .fetchAll(userId: widget.userId);
                                      if (mounted) setState(() {});
                                    });
                                  },
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
