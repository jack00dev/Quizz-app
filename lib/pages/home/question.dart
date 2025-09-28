import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quizz_app/models/question.dart';
import 'package:quizz_app/providers/question.provider.dart';
import 'package:quizz_app/questions/create.dart';
import 'package:quizz_app/questions/update.dart'; // 👈 Assure-toi que ce fichier existe

class QuestionPage extends StatefulWidget {
  final String? themeId;

  const QuestionPage({super.key, this.themeId});

  @override
  State<QuestionPage> createState() => _QuestionPageState();
}

class _QuestionPageState extends State<QuestionPage> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  String? selectedThemeId;

  @override
  void initState() {
    super.initState();
    final questionProvider = Provider.of<QuestionProvider>(context, listen: false);
    questionProvider.fetchQuestions();
    questionProvider.fetchThemes();

    selectedThemeId = widget.themeId;

    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showDialog(BuildContext context, QuestionModel question) {
    final questionProvider = Provider.of<QuestionProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('🗑️ Supprimer une question'),
          content: Text("Confirmez-vous la suppression de la question « ${question.content} » ?"),
          actions: [
            TextButton(
              child: const Text('Annuler'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Confirmer'),
              onPressed: () async {
                await questionProvider.deleteQuestion(question);
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final accentColor = const Color(0xFF0215ED);

    return Scaffold(
      appBar: AppBar(
        title: const Text('🎯 Questions par Thème'),
        backgroundColor: accentColor,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Consumer<QuestionProvider>(
          builder: (context, provider, child) {
            final themes = provider.themes;
            final questions = provider.questions;

            if (themes.isEmpty) {
              return const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF0215ED)),
                ),
              );
            }

            final selectedTheme = themes.firstWhere(
              (t) => t.id == selectedThemeId,
              orElse: () => themes.first,
            );

            final filteredQuestions = questions
                .where((q) => q.themeId == selectedTheme.id)
                .toList();

            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButton<String>(
                    value: selectedThemeId ?? themes.first.id,
                    isExpanded: true,
                    items: themes.map((theme) {
                      return DropdownMenuItem<String>(
                        value: theme.id,
                        child: Text(theme.title),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedThemeId = value;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Questions du thème : ${selectedTheme.title}",
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  if (filteredQuestions.isEmpty)
                    const Text(
                      "Aucune question disponible pour l'instant.",
                      style: TextStyle(fontStyle: FontStyle.italic),
                    )
                  else
                    Expanded(
                      child: ListView.builder(
                        itemCount: filteredQuestions.length,
                        itemBuilder: (context, index) {
                          final question = filteredQuestions[index];
                          return Card(
                            elevation: 3,
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              leading: CircleAvatar(
                                backgroundColor: accentColor.withOpacity(0.1),
                                child: const Icon(Icons.question_answer_outlined, color: Color(0xFF0215ED)),
                              ),
                              title: Text(
                                question.content,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: accentColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  "ID ${question.id ?? '-'}",
                                  style: TextStyle(color: accentColor, fontWeight: FontWeight.w500),
                                ),
                              ),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => UpdateQuestionScreen(question: question),
                                  ),
                                );
                              },
                              onLongPress: () => _showDialog(context, question),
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
      floatingActionButton: selectedThemeId != null
          ? FloatingActionButton.extended(
              icon: const Icon(Icons.add),
              label: const Text("Ajouter une question"),
              backgroundColor: accentColor,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CreateQuestionScreen(themeId: selectedThemeId!),
                  ),
                );
              },
            )
          : null,
    );
  }
}