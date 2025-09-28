import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quizz_app/models/phase.dart';
import 'package:quizz_app/phases/update.dart';
import 'package:quizz_app/providers/phase.provider.dart';

class PhasePage extends StatefulWidget {
  const PhasePage({super.key});

  @override
  State<PhasePage> createState() => _PhasePageState();
}

class _PhasePageState extends State<PhasePage> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    Provider.of<PhaseProvider>(context, listen: false).fetchPhases();

    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showDialog(BuildContext context, PhaseModel phase) {
    final phaseProvider = Provider.of<PhaseProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('🗑️ Supprimer une phase'),
          content: Text("Confirmez-vous la suppression de la phase « ${phase.title} » ?"),
          actions: [
            TextButton(
              child: const Text('Annuler'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Confirmer'),
              onPressed: () async {
                await phaseProvider.deletePhase(phase);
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

    return FadeTransition(
      opacity: _fadeAnimation,
      child: Consumer<PhaseProvider>(
        builder: (context, provider, child) {
          if (provider.phases.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF0215ED)),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            itemCount: provider.phases.length,
            itemBuilder: (context, index) {
              final phase = provider.phases[index];
              return Card(
                elevation: 3,
                margin: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  leading: CircleAvatar(
                    backgroundColor: accentColor.withOpacity(0.1),
                    child: const Icon(Icons.grade_outlined, color: Color(0xFF0215ED)),
                  ),
                  title: Text(
                    phase.title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text("Points/question : ${phase.pointsPerQuestion}"),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: accentColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      phase.niveau,
                      style: TextStyle(color: accentColor, fontWeight: FontWeight.w500),
                    ),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => UpdatePhaseScreen(phase: phase)),
                    );
                  },
                  onLongPress: () => _showDialog(context, phase),
                ),
              );
            },
          );
        },
      ),
    );
  }
}