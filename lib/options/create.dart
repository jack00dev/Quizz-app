import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quizz_app/models/option.dart';
import 'package:quizz_app/providers/option.provider.dart';

class CreateOptionScreen extends StatefulWidget {
  final String questionId;

  const CreateOptionScreen({super.key, required this.questionId});

  @override
  State<CreateOptionScreen> createState() => _CreateOptionScreenState();
}

class _CreateOptionScreenState extends State<CreateOptionScreen> {
  bool _isLoading = false;
  bool _isCorrect = false;
  final TextEditingController textController = TextEditingController();

  @override
  void dispose() {
    textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Créer une option"),
        backgroundColor: Colors.indigo,
      ),
      body: Padding(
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
                  "Nouvelle option",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo[700],
                  ),
                ),
                const SizedBox(height: 20),
                _buildTextField(
                  controller: textController,
                  label: "Texte de l'option",
                  hint: "Entrez l'option ici",
                  icon: Icons.text_fields,
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Switch(
                      value: _isCorrect,
                      activeColor: Colors.indigo,
                      onChanged: (value) {
                        setState(() => _isCorrect = value);
                      },
                    ),
                    const SizedBox(width: 10),
                    Text(
                      _isCorrect ? "Option correcte" : "Option incorrecte",
                      style: const TextStyle(fontSize: 16),
                    ),
                  ],
                ),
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
                      _isLoading ? "Chargement..." : "Enregistrer",
                      style: const TextStyle(fontSize: 16),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: _isLoading ? null : _handleSubmit,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _handleSubmit() async {
    final text = textController.text.trim();
    if (text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Le texte de l'option ne peut pas être vide")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final option = OptionModel(
        text: text,
        isCorrect: _isCorrect,
        questionId: widget.questionId,
      );

      await Provider.of<OptionProvider>(context, listen: false).addOption(option);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Option enregistrée avec succès")),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur : $e")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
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