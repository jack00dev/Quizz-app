import 'package:flutter/material.dart';
import 'package:quizz_app/models/answer.dart';
import 'package:quizz_app/models/phase.dart';
import 'package:quizz_app/models/question.dart';
import 'package:quizz_app/models/theme.dart';
import 'package:quizz_app/services/answer.api.dart';
import 'package:quizz_app/services/phase.api.dart';
import 'package:quizz_app/services/question.api.dart';
import 'package:quizz_app/services/theme.api.dart';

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

  /// -------------------------------
  /// FETCH GLOBAL
  /// -------------------------------
  Future<void> fetchAll({required String userId}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Récupération parallèle
      final results = await Future.wait([
        _phaseApi.getPhases(),
        _themeApi.getThemes(),
        _questionApi.getQuestions(),
      ]);

      final rawPhases = results[0] as List<PhaseModel>;
      final rawThemes = results[1] as List<ThemeModel>;
      final rawQuestions = results[2] as List<QuestionModel>;

      // Récupérer toutes les réponses utilisateur en parallèle
      final answersFutures = rawThemes.map((theme) async {
        try {
          final result = await _answerApi.getUserAnswers(
            userId,
            themeId: theme.id,
            phaseId: theme.phaseId,
          );
          return result ?? <AnswerModel>[]; // si null -> liste vide
        } catch (_) {
          return <AnswerModel>[]; // si erreur -> liste vide
        }
      }).toList();

      final answersLists = await Future.wait(answersFutures);
      final allAnswers = answersLists.expand((a) => a).toList();

      // Maj des états internes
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
        ..addAll(allAnswers);
    } catch (e) {
      _errorMessage = "Erreur de chargement : $e";
      debugPrint("❌ $_errorMessage");
    }

    _isLoading = false;
    notifyListeners();
  }

  /// -------------------------------
  /// CRUD QUESTIONS
  /// -------------------------------
  Future<void> addQuestion(QuestionModel question) async {
    try {
      await _questionApi.addQuestion(question);
      await fetchQuestions();
    } catch (e) {
      debugPrint("❌ Erreur addQuestion: $e");
    }
  }

  Future<void> updateQuestion(QuestionModel question) async {
    try {
      await _questionApi.updateQuestion(question);
      await fetchQuestions();
    } catch (e) {
      debugPrint("❌ Erreur updateQuestion: $e");
    }
  }

  Future<void> deleteQuestion(QuestionModel question) async {
    try {
      await _questionApi.deleteQuestion(question);
      await fetchQuestions();
    } catch (e) {
      debugPrint("❌ Erreur deleteQuestion: $e");
    }
  }

  /// -------------------------------
  /// FETCH INDIVIDUEL
  /// -------------------------------
  Future<void> fetchPhases() async {
    try {
      _phases
        ..clear()
        ..addAll(await _phaseApi.getPhases());
      notifyListeners();
    } catch (e) {
      debugPrint("❌ Erreur fetchPhases: $e");
    }
  }

  Future<void> fetchThemes() async {
    try {
      _themes
        ..clear()
        ..addAll(await _themeApi.getThemes());
      notifyListeners();
    } catch (e) {
      debugPrint("❌ Erreur fetchThemes: $e");
    }
  }

  Future<void> fetchQuestions() async {
    try {
      _questions
        ..clear()
        ..addAll(await _questionApi.getQuestions());
      notifyListeners();
    } catch (e) {
      debugPrint("❌ Erreur fetchQuestions: $e");
    }
  }

  /// -------------------------------
  /// SUBMIT REPONSES
  /// -------------------------------
  Future<void> submitUserAnswer(AnswerModel answer) async {
    try {
      final saved = await _answerApi.addAnswer(answer);
      if (saved != null) {
        _userAnswers.add(saved);
        notifyListeners();
      }
    } catch (e) {
      debugPrint("❌ Erreur submitUserAnswer: $e");
    }
  }

  /// -------------------------------
  /// UTILITAIRES
  /// -------------------------------
  List<QuestionModel> getQuestionsByPhase(String phaseId) {
    final themeIds = _themes
        .where((t) => t.phaseId == phaseId)
        .map((t) => t.id)
        .toList();
    return _questions.where((q) => themeIds.contains(q.themeId)).toList();
  }

  int getTotalPointsByPhase(String phaseId) =>
      getQuestionsByPhase(phaseId).fold(0, (sum, q) => sum + q.points);

  int getQuestionCountByPhase(String phaseId) =>
      getQuestionsByPhase(phaseId).length;

  bool isThemeCompleted(String themeId) =>
      _userAnswers.any((a) => a.themeId == themeId);

  bool isPhaseCompleted(String phaseId) =>
      _userAnswers.any((a) => a.phaseId == phaseId);

  int getScoreByTheme(String themeId) =>
      _userAnswers.where((a) => a.themeId == themeId).fold(0, (sum, a) => sum + a.score);

  int getTotalByTheme(String themeId) =>
      _userAnswers.where((a) => a.themeId == themeId).fold(0, (sum, a) => sum + a.total);

  bool isQuestionAnswered(String questionId) =>
      _userAnswers.any((a) => a.questionId == questionId);

  bool isThemeLocked(String themeId) {
    final themeQuestions =
        _questions.where((q) => q.themeId == themeId).map((q) => q.id).toSet();
    final answeredQuestions =
        _userAnswers.where((a) => a.themeId == themeId).map((a) => a.questionId).toSet();
    return themeQuestions.isNotEmpty && answeredQuestions.containsAll(themeQuestions);
  }
}
