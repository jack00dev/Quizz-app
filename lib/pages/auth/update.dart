import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quizz_app/models/user.dart';
import 'package:quizz_app/pages/home/main_dashboard.dart';
import 'package:quizz_app/providers/auth.dart';

class UpdateScreen extends StatefulWidget {
  final String email;
  final String userId;

  const UpdateScreen({super.key, required this.email, required this.userId});

  @override
  State<UpdateScreen> createState() => _UpdateScreenState();
}

class _UpdateScreenState extends State<UpdateScreen> {
  final TextEditingController nameController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Pré-remplir avec le nom actuel si disponible
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    nameController.text = authProvider.currentUser?.name ?? '';
  }

  Future<void> _handleUpdate() async {
    final name = nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Le nom ne peut pas être vide")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      final updatedUser = UserModel(
        id: widget.userId,
        email: widget.email,
        name: name,
      );

      final success = await authProvider.updateUser(updatedUser);

      setState(() => _isLoading = false);

      if (success) {
        // Profil mis à jour
        await showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text("Succès !"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                Icon(Icons.check_circle, color: Colors.green, size: 60),
                SizedBox(height: 10),
                Text("Votre profil a été mis à jour avec succès."),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(); // fermer le dialogue
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const MainDashboard()),
                  );
                },
                child: const Text("Continuer"),
              ),
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Échec de la mise à jour")),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      print("Erreur update : $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Erreur réseau ou serveur")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Compléter le profil")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Email : ${widget.email}",
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: "Nom",
                hintText: "Entrez votre nom",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleUpdate,
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Valider"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
