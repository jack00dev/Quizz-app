import 'package:flutter/material.dart';
import 'package:quizz_app/models/answer.dart';
import 'package:quizz_app/models/option.dart';
import 'package:quizz_app/models/question.dart';
import 'package:quizz_app/models/user.dart';
import 'package:quizz_app/services/answer.api.dart';
import 'package:quizz_app/services/option.api.dart';
import 'package:quizz_app/services/question.api.dart';
import 'package:quizz_app/services/user.api.dart';

class AnswerProvider with ChangeNotifier {
  final AnswerApiService _answerApi = AnswerApiService();
  final UserApiService _userApi = UserApiService();
  final QuestionApiService _questionApi = QuestionApiService();
  final OptionApiService _optionApi = OptionApiService();

  final List<AnswerModel> _answers = [];
  final List<UserModel> _users = [];
  final List<QuestionModel> _questions = [];
  final List<OptionModel> _options = [];

  List<AnswerModel> get answers => List.unmodifiable(_answers);
  List<UserModel> get users => List.unmodifiable(_users);
  List<QuestionModel> get questions => List.unmodifiable(_questions);
  List<OptionModel> get options => List.unmodifiable(_options);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  /// Récupérer toutes les réponses
  Future<void> fetchAnswers() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _answerApi.getAnswers();
      _answers
        ..clear()
        ..addAll(result);
    } catch (e) {
      _errorMessage = "Erreur lors du chargement des réponses : $e";
      debugPrint("❌ $_errorMessage");
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Ajouter une réponse
  Future<void> addAnswer(AnswerModel answer) async {
    try {
      final saved = await _answerApi.addAnswer(answer);
      if (saved != null) {
        _answers.add(saved);
        notifyListeners();
      }
    } catch (e) {
      debugPrint("❌ Erreur addAnswer: $e");
    }
  }

  /// Mettre à jour une réponse
  Future<void> updateAnswer(AnswerModel answer) async {
    try {
      final updated = await _answerApi.updateAnswer(answer);
      if (updated != null) {
        final index = _answers.indexWhere((a) => a.id == updated.id);
        if (index != -1) {
          _answers[index] = updated;
          notifyListeners();
        }
      }
    } catch (e) {
      debugPrint("❌ Erreur updateAnswer: $e");
    }
  }

  /// Supprimer une réponse
  Future<void> deleteAnswer(AnswerModel answer) async {
    try {
      final success = await _answerApi.deleteAnswer(answer.id ?? '');
      if (success) {
        _answers.removeWhere((a) => a.id == answer.id);
        notifyListeners();
      }
    } catch (e) {
      debugPrint("❌ Erreur deleteAnswer: $e");
    }
  }

  /// Récupérer les utilisateurs
  Future<void> fetchUsers() async {
    try {
      final result = await _userApi.getUsers();
      _users
        ..clear()
        ..addAll(result);
      notifyListeners();
    } catch (e) {
      debugPrint("❌ Erreur fetchUsers: $e");
    }
  }

  /// Récupérer les questions
  Future<void> fetchQuestions() async {
    try {
      final result = await _questionApi.getQuestions();
      _questions
        ..clear()
        ..addAll(result);
      notifyListeners();
    } catch (e) {
      debugPrint("❌ Erreur fetchQuestions: $e");
    }
  }

  /// Récupérer les options
  Future<void> fetchOptions() async {
    try {
      final result = await _optionApi.getOptions();
      _options
        ..clear()
        ..addAll(result);
      notifyListeners();
    } catch (e) {
      debugPrint("❌ Erreur fetchOptions: $e");
    }
  }

  /// Filtrer les réponses par utilisateur
  List<AnswerModel> getAnswersByUser(String userId) {
    return _answers.where((a) => a.userId == userId).toList();
  }

  /// Filtrer les réponses par question
  List<AnswerModel> getAnswersByQuestion(String questionId) {
    return _answers.where((a) => a.questionId == questionId).toList();
  }

  /// Filtrer les réponses par thème
  List<AnswerModel> getAnswersByTheme(String themeId) {
    return _answers.where((a) => a.themeId == themeId).toList();
  }

  /// Filtrer les réponses par phase
  List<AnswerModel> getAnswersByPhase(String phaseId) {
    return _answers.where((a) => a.phaseId == phaseId).toList();
  }

  /// Soumettre une réponse avec horodatage
  Future<void> submitAnswer(AnswerModel answer) async {
    try {
      final timestampedAnswer = AnswerModel(
        id: answer.id,
        userId: answer.userId,
        questionId: answer.questionId,
        optionId: answer.optionId,
        themeId: answer.themeId,
        phaseId: answer.phaseId,
        score: answer.score,
        total: answer.total,
        timestamp: DateTime.now(),
      );

      final saved = await _answerApi.addAnswer(timestampedAnswer);
      if (saved != null) {
        _answers.add(saved);
        notifyListeners();
      }
    } catch (e) {
      debugPrint("❌ Erreur submitAnswer: $e");
    }
  }
}