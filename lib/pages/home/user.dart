import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quizz_app/models/user.dart';
import 'package:quizz_app/providers/user.provider.dart';
import 'package:quizz_app/users/update.dart';
import 'package:quizz_app/users/create.dart'; // ✅ Assure-toi que ce fichier existe

class UserPage extends StatefulWidget {
  const UserPage({super.key});

  @override
  State<UserPage> createState() => _UserPageState();
}

class _UserPageState extends State<UserPage> {
  @override
  void initState() {
    super.initState();
    Provider.of<UserProvider>(context, listen: false).fetchUsers();
  }

  void _showDialog(BuildContext context, UserModel user) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Supprimer un utilisateur'),
          content: Text("Confirmez-vous la suppression de ${user.name} ?"),
          actions: <Widget>[
            TextButton(
              child: const Text('Confirmer'),
              onPressed: () async {
                await userProvider.deleteUser(user);
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Annuler'),
              onPressed: () {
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
    return Scaffold(
      appBar: AppBar(
        title: const Text("👥 Liste des utilisateurs"),
        backgroundColor: const Color.fromARGB(255, 2, 237, 88),
        foregroundColor: Colors.white,
      ),
      body: Consumer<UserProvider>(
        builder: (context, provider, child) {
          final users = provider.users;

          if (users.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  Color.fromARGB(255, 2, 237, 88),
                ),
              ),
            );
          }

          return ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              return ListTile(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => UpdateScreen(user: user),
                    ),
                  );
                },
                onLongPress: () {
                  _showDialog(context, user);
                },
                leading: const Icon(Icons.person),
                title: Text(user.name),
                subtitle: Text(user.email),
                trailing: const Icon(Icons.edit),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const CreateUserScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text("Ajouter"),
        backgroundColor: const Color.fromARGB(255, 2, 237, 88),
        foregroundColor: Colors.white,
      ),
    );
  }
}