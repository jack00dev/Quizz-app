import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quizz_app/pages/home/question.dart';
import 'package:quizz_app/pages/quizz/question.dart';
import 'package:quizz_app/providers/theme.provider.dart';
import 'package:quizz_app/themes/create.dart';

class ThemePage extends StatefulWidget {
  final String? phaseId;
  const ThemePage({super.key, this.phaseId});

  @override
  State<ThemePage> createState() => _ThemePageState();
}

class _ThemePageState extends State<ThemePage> {
  String? selectedPhaseId;

  @override
  void initState() {
    super.initState();
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    themeProvider.fetchThemes();
    themeProvider.fetchPhases();
    selectedPhaseId = widget.phaseId;
  }

  @override
  Widget build(BuildContext context) {
    const accentColor = Color(0xFF0215ED);

    return Scaffold(
      appBar: AppBar(
        title: const Text('🎨 Thèmes par Phase'),
        backgroundColor: accentColor,
        foregroundColor: Colors.white,
      ),
      body: Consumer<ThemeProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final phases = provider.phases;
          final themes = provider.themes;

          if (phases.isEmpty) {
            return const Center(child: Text("Aucune phase disponible."));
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
                DropdownButton<String>(
                  value: selectedPhaseId ?? phases.first.id,
                  isExpanded: true,
                  items: phases
                      .map((phase) =>
                          DropdownMenuItem(value: phase.id, child: Text(phase.title)))
                      .toList(),
                  onChanged: (value) {
                    setState(() => selectedPhaseId = value);
                  },
                ),
                const SizedBox(height: 16),
                Text(
                  "Thèmes de la phase : ${selectedPhase.title}",
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                filteredThemes.isEmpty
                    ? const Text(
                        "Aucun thème disponible pour l'instant.",
                        style: TextStyle(fontStyle: FontStyle.italic),
                      )
                    : Expanded(
                        child: ListView.builder(
                          itemCount: filteredThemes.length,
                          itemBuilder: (context, index) {
                            final theme = filteredThemes[index];
                            final isLocked = provider.isThemeLocked(theme.id!);
                            final userScore = provider.getThemeScore(theme.id!);

                            return Card(
                              margin: const EdgeInsets.symmetric(vertical: 8),
                              child: ListTile(
                                title: Text(theme.title),
                                trailing: isLocked
                                    ? Text("🔒 $userScore pts")
                                    : null,
                                onTap: isLocked
                                    ? null
                                    : () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => QuestionPage(
                                                themeId: theme.id),
                                          ),
                                        );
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
      floatingActionButton: selectedPhaseId != null
          ? FloatingActionButton.extended(
              icon: const Icon(Icons.add),
              label: const Text("Ajouter un thème"),
              backgroundColor: accentColor,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        CreateThemeScreen(phaseId: selectedPhaseId!),
                  ),
                );
              },
            )
          : null,
    );
  }
}
