import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quizz_app/models/phase.dart';
import 'package:quizz_app/pages/home/theme.dart';
import 'package:quizz_app/providers/phase.provider.dart';

class UpdatePhaseScreen extends StatefulWidget {
  final PhaseModel? phase;

  UpdatePhaseScreen({required this.phase});

  @override
  State<UpdatePhaseScreen> createState() => _UpdatePhaseScreenState();
}

class _UpdatePhaseScreenState extends State<UpdatePhaseScreen> {
  bool _isLoading = false;

  late TextEditingController titleController;
  late TextEditingController descriptionController;
  late TextEditingController pointsPerQuestionController;
  late TextEditingController niveauController;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.phase?.title ?? '');
    descriptionController = TextEditingController(
      text: widget.phase?.description ?? '',
    );
    pointsPerQuestionController = TextEditingController(
      text: widget.phase?.pointsPerQuestion.toString() ?? '',
    );
    niveauController = TextEditingController(text: widget.phase?.niveau ?? '');
  }

  @override
  Widget build(BuildContext context) {
    final phaseProvider = Provider.of<PhaseProvider>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: Text("Modifier : ${widget.phase?.title ?? 'Phase'}"),
        backgroundColor: Colors.indigo,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Modification de la phase",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.indigo[700],
                  ),
                ),
                const SizedBox(height: 20),
                _buildTextField(
                  titleController,
                  "Titre",
                  "Entrez le titre ici",
                  Icons.title,
                ),
                const SizedBox(height: 15),
                _buildTextField(
                  descriptionController,
                  "Description",
                  "Entrez une description",
                  Icons.description,
                ),
                const SizedBox(height: 15),
                _buildTextField(
                  pointsPerQuestionController,
                  "Points",
                  "Points par question",
                  Icons.score,
                  isNumber: true,
                ),
                const SizedBox(height: 15),
                _buildTextField(
                  niveauController,
                  "Niveau",
                  "Entrez le niveau",
                  Icons.bar_chart,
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
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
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
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () async {
                      if (!_isLoading &&
                          titleController.text.isNotEmpty &&
                          descriptionController.text.isNotEmpty &&
                          pointsPerQuestionController.text.isNotEmpty &&
                          niveauController.text.isNotEmpty) {
                        setState(() => _isLoading = true);

                        try {
                          final updatedPhase = PhaseModel(
                            id: widget.phase?.id,
                            title: titleController.text,
                            description: descriptionController.text,
                            pointsPerQuestion: int.parse(
                              pointsPerQuestionController.text,
                            ),
                            niveau: niveauController.text,
                          );

                          await phaseProvider.updatePhase(updatedPhase);

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Phase mise à jour avec succès"),
                            ),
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

      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          if (widget.phase?.id != null) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ThemePage(phaseId: widget.phase!.id),
              ),
            );
          } else {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text("Phase non définie")));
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
        border: OutlineInputBorder(),
      ),
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
    );
  }
}
