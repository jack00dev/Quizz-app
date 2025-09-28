import 'package:flutter/material.dart';
import 'package:quizz_app/models/option.dart';
import 'package:quizz_app/models/question.dart';
import 'package:quizz_app/services/option.api.dart';
import 'package:quizz_app/services/question.api.dart';

class OptionProvider with ChangeNotifier {
  final OptionApiService _optionApi = OptionApiService();
  final QuestionApiService _questionApi = QuestionApiService();

  final List<OptionModel> _options = [];
  final List<QuestionModel> _questions = [];

  List<OptionModel> get options => List.unmodifiable(_options);
  List<QuestionModel> get questions => List.unmodifiable(_questions);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  /// Récupérer toutes les options
  Future<void> fetchOptions() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _optionApi.getOptions();
      _options
        ..clear()
        ..addAll(result);
    } catch (e) {
      _errorMessage = "Erreur lors du chargement des options : $e";
      debugPrint("❌ $_errorMessage");
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Récupérer toutes les questions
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

  /// Ajouter une option
  Future<void> addOption(OptionModel option) async {
    try {
      await _optionApi.addOption(option);
      await fetchOptions();
    } catch (e) {
      debugPrint("❌ Erreur addOption: $e");
    }
  }

  /// Mettre à jour une option
  Future<void> updateOption(OptionModel option) async {
    try {
      await _optionApi.updateOption(option);
      await fetchOptions();
    } catch (e) {
      debugPrint("❌ Erreur updateOption: $e");
    }
  }

  /// Supprimer une option
  Future<void> deleteOption(OptionModel option) async {
    try {
      await _optionApi.deleteOption(option);
      await fetchOptions();
    } catch (e) {
      debugPrint("❌ Erreur deleteOption: $e");
    }
  }

  /// Obtenir les options liées à une question
  List<OptionModel> getOptionsByQuestion(String questionId) {
    if (questionId.isEmpty || _options.isEmpty) return [];
    return _options.where((o) => o.questionId == questionId).toList();
  }

  /// Obtenir une question par son ID
  QuestionModel? getQuestionById(String id) {
    if (id.isEmpty || _questions.isEmpty) return null;
    return _questions.firstWhere(
      (q) => q.id == id,
      orElse: () => QuestionModel(
        id: id,
        content: 'Question inconnue',
        themeId: '',
        options: [],
        correctAnswers: [],
      ),
    );
  }

  /// Vérifie si une option est correcte pour une question
  bool isOptionCorrect(String questionId, String optionId) {
    final question = getQuestionById(questionId);
    return question?.correctAnswers.contains(optionId) ?? false;
  }
}