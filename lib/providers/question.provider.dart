import 'package:flutter/material.dart';
import 'package:quizz_app/models/phase.dart';
import 'package:quizz_app/models/question.dart';
import 'package:quizz_app/models/theme.dart';
import 'package:quizz_app/models/answer.dart';
import 'package:quizz_app/services/phase.api.dart';
import 'package:quizz_app/services/question.api.dart';
import 'package:quizz_app/services/theme.api.dart';
import 'package:quizz_app/services/answer.api.dart';

class QuestionProvider with ChangeNotifier {
  final QuestionApiService _questionApi = QuestionApiService();
  final ThemeApiService _themeApi = ThemeApiService();
  final PhaseApiService _phaseApi = PhaseApiService();
  final AnswerApiService _answerApi = AnswerApiService();

  final List<QuestionModel> _questions = [];
  final List<ThemeModel> _themes = [];
  final List<PhaseModel> _phases = [];
  final List<AnswerModel> _userAnswers = [];

  List<QuestionModel> get questions => List.unmodifiable(_questions);
  List<ThemeModel> get themes => List.unmodifiable(_themes);
  List<PhaseModel> get phases => List.unmodifiable(_phases);
  List<AnswerModel> get userAnswers => List.unmodifiable(_userAnswers);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  /// Chargement global des données
  Future<void> fetchAll({required String userId}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final rawPhases = await _phaseApi.getPhases();
      final rawThemes = await _themeApi.getThemes();
      final rawQuestions = await _questionApi.getQuestions();
      final rawAnswers = await _answerApi.getUserAnswers(userId);

      _phases
        ..clear()
        ..addAll(rawPhases);
      _themes
        ..clear()
        ..addAll(rawThemes);
      _questions
        ..clear()
        ..addAll(rawQuestions);
      _userAnswers
        ..clear()
        ..addAll(rawAnswers.map((e) => AnswerModel.fromJson(e as Map<String, dynamic>)));
    } catch (e) {
      _errorMessage = "Erreur de chargement : $e";
      debugPrint("❌ $_errorMessage");
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Ajout, mise à jour, suppression
  Future<void> addQuestion(QuestionModel question) async {
    await _questionApi.addQuestion(question);
    await fetchQuestions();
  }

  Future<void> updateQuestion(QuestionModel question) async {
    await _questionApi.updateQuestion(question);
    await fetchQuestions();
  }

  Future<void> deleteQuestion(QuestionModel question) async {
    await _questionApi.deleteQuestion(question);
    await fetchQuestions();
  }

  /// Chargement individuel
  Future<void> fetchPhases() async {
    final result = await _phaseApi.getPhases();
    _phases
      ..clear()
      ..addAll(result);
    notifyListeners();
  }

  Future<void> fetchThemes() async {
    final result = await _themeApi.getThemes();
    _themes
      ..clear()
      ..addAll(result);
    notifyListeners();
  }

  Future<void> fetchQuestions() async {
    final result = await _questionApi.getQuestions();
    _questions
      ..clear()
      ..addAll(result);
    notifyListeners();
  }

  Future<void> fetchUserAnswers({required String userId}) async {
    try {
      final result = await _answerApi.getUserAnswers(userId);
      _userAnswers
        ..clear()
        ..addAll(result.map((e) => AnswerModel.fromJson(e as Map<String, dynamic>)));
      notifyListeners();
    } catch (e) {
      debugPrint("❌ Erreur fetchUserAnswers: $e");
      _userAnswers.clear();
      notifyListeners();
    }
  }

  /// Utilitaires
  List<QuestionModel> getQuestionsByPhase(String phaseId) {
    final themeIds = _themes.where((t) => t.phaseId == phaseId).map((t) => t.id).toList();
    return _questions.where((q) => themeIds.contains(q.themeId)).toList();
  }

  int getTotalPointsByPhase(String phaseId) {
    return getQuestionsByPhase(phaseId).fold(0, (sum, q) => sum + q.points);
  }

  int getQuestionCountByPhase(String phaseId) {
    return getQuestionsByPhase(phaseId).length;
  }

  bool isThemeCompleted(String themeId) {
    return _userAnswers.any((a) => a.themeId == themeId);
  }

  bool isPhaseCompleted(String phaseId) {
    return _userAnswers.any((a) => a.phaseId == phaseId);
  }

  int getScoreByTheme(String themeId) {
    final answers = _userAnswers.where((a) => a.themeId == themeId);
    return answers.fold(0, (sum, a) => sum + a.score);
  }

  int getTotalByTheme(String themeId) {
    final answers = _userAnswers.where((a) => a.themeId == themeId);
    return answers.fold(0, (sum, a) => sum + a.total);
  }

  bool isQuestionAnswered(String questionId) {
    return _userAnswers.any((a) => a.questionId == questionId);
  }
}