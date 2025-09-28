import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quizz_app/models/question.dart';
import 'package:quizz_app/pages/home/option.dart';
import 'package:quizz_app/providers/question.provider.dart';

class UpdateQuestionScreen extends StatefulWidget {
  final QuestionModel? question;

  const UpdateQuestionScreen({super.key, required this.question});

  @override
  State<UpdateQuestionScreen> createState() => _UpdateQuestionScreenState();
}

class _UpdateQuestionScreenState extends State<UpdateQuestionScreen> {
  bool _isLoading = false;
  late TextEditingController contentController;

  @override
  void initState() {
    super.initState();
    contentController = TextEditingController(text: widget.question?.content ?? '');
  }

  @override
  void dispose() {
    contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final questionProvider = Provider.of<QuestionProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: Text("Modifier : ${widget.question?.content ?? 'Question'}"),
        backgroundColor: Colors.indigo,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Modification du question",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo[700],
                  ),
                ),
                const SizedBox(height: 20),
                _buildTextField(contentController, "Texte de la question", "Entrez la question ici", Icons.title),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : const Icon(Icons.save),
                    label: Text(
                      _isLoading ? "Chargement..." : "Mettre à jour",
                      style: const TextStyle(fontSize: 16),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: _isLoading
                        ? null
                        : () async {
                            if (contentController.text.trim().isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("La question ne peut pas être vide")),
                              );
                              return;
                            }

                            setState(() => _isLoading = true);

                            try {
                              final updatedQuestion = QuestionModel(
                                id: widget.question?.id,
                                content: contentController.text.trim(),
                                themeId: widget.question?.themeId ?? '', options: [], correctAnswers: [],
                              );

                              await questionProvider.updateQuestion(updatedQuestion);

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Question mis à jour avec succès")),
                              );
                              Navigator.pop(context);
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("Erreur : $e")),
                              );
                            } finally {
                              setState(() => _isLoading = false);
                            }
                          },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          if (widget.question?.id != null) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => OptionPage(questionId: widget.question!.id!),
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Question non défini")),
            );
          }
        },
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    String hint,
    IconData icon, {
    bool isNumber = false,
  }) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
      ),
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
    );
  }
}