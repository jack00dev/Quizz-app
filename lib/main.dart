import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quizz_app/providers/answer.provider.dart';
import 'package:quizz_app/providers/auth.dart';
import 'package:quizz_app/pages/auth/login.dart';
import 'package:quizz_app/providers/option.provider.dart';
import 'package:quizz_app/providers/phase.provider.dart';
import 'package:quizz_app/providers/question.provider.dart';
import 'package:quizz_app/providers/stat.provider.dart';
import 'package:quizz_app/providers/theme.provider.dart';
import 'package:quizz_app/providers/user.provider.dart';


void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => StatProvider()), 
        ChangeNotifierProvider(create: (_) => UserProvider()), 
        ChangeNotifierProvider(create: (_) => PhaseProvider()), 
        ChangeNotifierProvider(create: (_) => ThemeProvider()), 
        ChangeNotifierProvider(create: (_) => QuestionProvider()), 
        ChangeNotifierProvider(create: (_) => OptionProvider()), 
        ChangeNotifierProvider(create: (_) => AnswerProvider()), 
        ChangeNotifierProvider(create: (_) => StatProvider()), 
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Quizz App',
      theme: ThemeData(primarySwatch: Colors.green),
      home: const LoginScreen(),
    );
  }
}
