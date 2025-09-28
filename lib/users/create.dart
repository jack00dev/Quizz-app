import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quizz_app/models/user.dart';
import 'package:quizz_app/providers/user.provider.dart';

class CreateUserScreen extends StatefulWidget {
  const CreateUserScreen({super.key});

  @override
  State<CreateUserScreen> createState() => _CreateUserScreenState();
}

class _CreateUserScreenState extends State<CreateUserScreen> {
  bool _isLoading = false;
  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    TextEditingController nameController = TextEditingController();
    TextEditingController emailController = TextEditingController();

    return Scaffold(
      appBar: AppBar(title: Text("Créer un contact")),

      body: Column(
        children: [
          Text("Création de contact"),
          TextField(
            controller: nameController,
            decoration: InputDecoration(
              label: Text("Nom"),
              hintText: "Entrez le nom ici",
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.name,
            onChanged: (value) {
              //
            },
          ),
          TextField(
            controller: emailController,
            decoration: InputDecoration(
              label: Text("Email"),
              hintText: "Entrez l'email ici",
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.emailAddress,
            onChanged: (value) {
              //
            },
          ),
          

          ElevatedButton(
            onPressed: () async {
              try {
                if (!_isLoading &&
                    nameController.text != "" &&
                    emailController.text != "" ) {
                  setState(() {
                    _isLoading = true;
                  });
                  UserModel user = UserModel(
                    name: nameController.text,
                    email: emailController.text,
                  );
                  await userProvider.addUser(user);

                  setState(() {
                    _isLoading = false;
                  });
                }
              } catch (e) {
                setState(() {
                  _isLoading = false;
                });
              }
            },
            child: _isLoading
                ? const CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Color.fromARGB(255, 255, 255, 255)),
                  )
                : Text(
                    "Enrégistrer",
                    style: TextStyle(color: Color.fromARGB(255, 0, 37, 130), fontSize: 16),
                  ),
          ),
        ],
      ),
    );
  }
}
