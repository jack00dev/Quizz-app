import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quizz_app/models/phase.dart';
import 'package:quizz_app/providers/phase.provider.dart';

class CreatePhaseScreen extends StatefulWidget {
  const CreatePhaseScreen({super.key});

  @override
  State<CreatePhaseScreen> createState() => _CreatePhaseScreenState();
}

class _CreatePhaseScreenState extends State<CreatePhaseScreen> {
  bool _isLoading = false;

  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final pointsPerQuestionController = TextEditingController();
  final niveauController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final phaseProvider = Provider.of<PhaseProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Créer une phase"),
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
                  "Nouvelle phase",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo[700],
                  ),
                ),
                const SizedBox(height: 20),
                _buildTextField(titleController, "Titre", "Entrez le titre ici", Icons.title),
                const SizedBox(height: 15),
                _buildTextField(descriptionController, "Description", "Entrez une description", Icons.description),
                const SizedBox(height: 15),
                _buildTextField(pointsPerQuestionController, "Points", "Points par question", Icons.score, isNumber: true),
                const SizedBox(height: 15),
                _buildTextField(niveauController, "Niveau", "Entrez le niveau", Icons.bar_chart),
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
                    onPressed: () async {
                      if (!_isLoading &&
                          titleController.text.isNotEmpty &&
                          descriptionController.text.isNotEmpty &&
                          pointsPerQuestionController.text.isNotEmpty &&
                          niveauController.text.isNotEmpty) {
                        setState(() => _isLoading = true);

                        try {
                          final phase = PhaseModel(
                            title: titleController.text,
                            description: descriptionController.text,
                            pointsPerQuestion: int.parse(pointsPerQuestionController.text),
                            niveau: niveauController.text,
                          );

                          await phaseProvider.addPhase(phase);

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text("Phase enregistrée avec succès")),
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
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, String hint, IconData icon, {bool isNumber = false}) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(),
      ),
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
    );
  }
}