import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quizz_app/models/theme.dart';
import 'package:quizz_app/providers/theme.provider.dart';
import 'package:quizz_app/themes/create.dart';
import 'package:quizz_app/themes/update.dart';

class ThemePage extends StatefulWidget {
  final String? phaseId;

  const ThemePage({super.key, this.phaseId});

  @override
  State<ThemePage> createState() => _ThemePageState();
}

class _ThemePageState extends State<ThemePage>
  with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  String? selectedPhaseId;

  @override
  void initState() {
    super.initState();
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    themeProvider.fetchThemes();
    themeProvider.fetchPhases();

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
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showDialog(BuildContext context, ThemeModel theme) {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('🗑️ Supprimer un thème'),
          content: Text(
            "Confirmez-vous la suppression du thème « ${theme.title} » ?",
          ),
          actions: [
            TextButton(
              child: const Text('Annuler'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Confirmer'),
              onPressed: () async {
                await themeProvider.deleteTheme(theme);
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
        title: const Text('🎨 Thèmes par Phase'),
        backgroundColor: accentColor,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Consumer<ThemeProvider>(
          builder: (context, provider, child) {
            final phases = provider.phases;
            final themes = provider.themes;

            if (phases.isEmpty) {
              return const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF0215ED)),
                ),
              );
            }

            final selectedPhase = phases.firstWhere(
              (p) => p.id == selectedPhaseId,
              orElse: () => phases.first,
            );

            final filteredThemes = themes
                .where((t) => t.phaseId == selectedPhase.id)
                .toList();

            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DropdownButton<String>(
                    value: selectedPhaseId ?? phases.first.id,
                    isExpanded: true,
                    items: phases.map((phase) {
                      return DropdownMenuItem<String>(
                        value: phase.id,
                        child: Text(phase.title),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedPhaseId = value;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Thèmes de la phase : ${selectedPhase.title}",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (filteredThemes.isEmpty)
                    const Text(
                      "Aucun thème disponible pour l'instant.",
                      style: TextStyle(fontStyle: FontStyle.italic),
                    )
                  else
                    Expanded(
                      child: ListView.builder(
                        itemCount: filteredThemes.length,
                        itemBuilder: (context, index) {
                          final theme = filteredThemes[index];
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
                                backgroundColor: accentColor.withOpacity(0.1),
                                child: const Icon(
                                  Icons.category_outlined,
                                  color: Color(0xFF0215ED),
                                ),
                              ),
                              title: Text(
                                theme.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: accentColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  "ID ${theme.id ?? '-'}",
                                  style: TextStyle(
                                    color: accentColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        UpdateThemeScreen(theme: theme),
                                  ),
                                );
                              },
                              onLongPress: () => _showDialog(context, theme),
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

      floatingActionButton: selectedPhaseId != null
          ? FloatingActionButton.extended(
              icon: const Icon(Icons.add),
              label: const Text("Ajouter un thème"),
              backgroundColor: accentColor,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CreateThemeScreen(
                      phaseId: selectedPhaseId!,
                    ), // 👈 à créer
                  ),
                );
              },
            )
          : null,
    );
  }
}
