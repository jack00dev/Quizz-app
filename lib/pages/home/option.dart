import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quizz_app/models/option.dart';
import 'package:quizz_app/providers/option.provider.dart';
import 'package:quizz_app/options/create.dart';
import 'package:quizz_app/options/update.dart';

class OptionPage extends StatefulWidget {
  final String? questionId;

  const OptionPage({super.key, this.questionId});

  @override
  State<OptionPage> createState() => _OptionPageState();
}

class _OptionPageState extends State<OptionPage> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  String? selectedQuestionId;

  @override
  void initState() {
    super.initState();
    final optionProvider = Provider.of<OptionProvider>(context, listen: false);
    optionProvider.fetchOptions();
    optionProvider.fetchQuestions();

    selectedQuestionId = widget.questionId;

    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showDialog(BuildContext context, OptionModel option) {
    final optionProvider = Provider.of<OptionProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('🗑️ Supprimer une option'),
          content: Text("Confirmez-vous la suppression de l'option « ${option.text} » ?"),
          actions: [
            TextButton(
              child: const Text('Annuler'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Confirmer'),
              onPressed: () async {
                await optionProvider.deleteOption(option);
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
        title: const Text('🧩 Options par Question'),
        backgroundColor: accentColor,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Consumer<OptionProvider>(
          builder: (context, provider, child) {
            final questions = provider.questions;
            final options = provider.options;

            if (questions.isEmpty) {
              return const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF0215ED)),
                ),
              );
            }

            final selectedQuestion = questions.firstWhere(
              (q) => q.id == selectedQuestionId,
              orElse: () => questions.first,
            );

            final filteredOptions = options
                .where((o) => o.questionId == selectedQuestion.id)
                .toList();

            final correctOptions = filteredOptions.where((o) => o.isCorrect).toList();

            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButton<String>(
                    value: selectedQuestionId ?? questions.first.id,
                    isExpanded: true,
                    items: questions.map((question) {
                      return DropdownMenuItem<String>(
                        value: question.id,
                        child: Text(question.content),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedQuestionId = value;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Options de la question : ${selectedQuestion.content}",
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  if (correctOptions.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("✅ Bonnes réponses :", style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          ...correctOptions.map((o) => Text("- ${o.text}")).toList(),
                        ],
                      ),
                    ),
                  if (filteredOptions.isEmpty)
                    const Text(
                      "Aucune option disponible pour l'instant.",
                      style: TextStyle(fontStyle: FontStyle.italic),
                    )
                  else
                    Expanded(
                      child: ListView.builder(
                        itemCount: filteredOptions.length,
                        itemBuilder: (context, index) {
                          final option = filteredOptions[index];
                          return Card(
                            elevation: 3,
                            margin: const EdgeInsets.symmetric(vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              leading: CircleAvatar(
                                backgroundColor: accentColor.withOpacity(0.1),
                                child: Icon(
                                  option.isCorrect ? Icons.check : Icons.close,
                                  color: option.isCorrect ? Colors.green : Colors.red,
                                ),
                              ),
                              title: Text(
                                option.text,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              trailing: Text(
                                "ID ${option.id ?? '-'}",
                                style: TextStyle(color: accentColor, fontWeight: FontWeight.w500),
                              ),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => UpdateOptionScreen(option: option),
                                  ),
                                );
                              },
                              onLongPress: () => _showDialog(context, option),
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
      floatingActionButton: selectedQuestionId != null
          ? FloatingActionButton.extended(
              icon: const Icon(Icons.add),
              label: const Text("Ajouter une option"),
              backgroundColor: accentColor,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CreateOptionScreen(questionId: selectedQuestionId!),
                  ),
                );
              },
            )
          : null,
    );
  }
}