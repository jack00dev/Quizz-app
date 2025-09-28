import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quizz_app/pages/home/phase.dart';
import 'package:quizz_app/pages/home/stat.dart';
import 'package:quizz_app/pages/home/rank.dart';
import 'package:quizz_app/pages/auth/update.dart';
import 'package:quizz_app/pages/auth/login.dart';
import 'package:quizz_app/pages/home/user.dart';
import 'package:quizz_app/pages/quizz/phase.dart';
import 'package:quizz_app/phases/create.dart';
import 'package:quizz_app/providers/auth.dart';

class MainDashboard extends StatefulWidget {
  const MainDashboard({super.key});

  @override
  State<MainDashboard> createState() => _MainDashboardState();
}

class _MainDashboardState extends State<MainDashboard> {
  int _selectedIndex = 0;

  final List<Widget> _pages = const [
    StatPage(userId: '',),
    PhasePage(),
    UserPhasePage(),
    UserPage(),
    RankPage(),
  ];

  final List<String> _titles = ["Dev QuiZz", "Phase", "QuiZz", "Utilisateur","Rang"];

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _titles[_selectedIndex],
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color.fromARGB(255, 1, 58, 173),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle, color: Colors.white),
            onPressed: () => _showProfileDialog(context, authProvider),
          ),
        ],
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        selectedItemColor: const Color.fromARGB(255, 1, 44, 173),
        unselectedItemColor: Colors.grey,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Stat"),
          BottomNavigationBarItem(icon: Icon(Icons.grade), label: "Phase"),
          BottomNavigationBarItem(icon: Icon(Icons.question_mark), label: "QuiZz"),
          BottomNavigationBarItem(icon: Icon(Icons.group), label: "Utilisateur"),
          BottomNavigationBarItem(icon: Icon(Icons.emoji_events), label: "Rang"),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => CreatePhaseScreen()),
          );
        },
      ),
    );
  }

  void _showProfileDialog(BuildContext context, AuthProvider authProvider) {
    final user = authProvider.currentUser;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Profil"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(
              radius: 35,
              backgroundColor: Colors.blue,
              child: Icon(Icons.account_circle, size: 50, color: Colors.white),
            ),
            const SizedBox(height: 15),
            Text("Nom : ${user?.name ?? ''}"),
            Text("Email : ${user?.email ?? ''}"),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);

              // 🔹 Sécurisation de l'ID avant navigation
              if (user != null && user.id != null && user.id!.isNotEmpty) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => UpdateScreen(
                      email: user.email,
                      userId: user.id!,
                    ),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Impossible de modifier le profil : ID manquant")),
                );
              }
            },
            child: const Text("Modifier"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await authProvider.logout();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
            child: const Text("Se déconnecter", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
