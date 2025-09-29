import 'package:flutter/material.dart';
import 'package:quizz_app/models/answer.dart';
import 'package:quizz_app/models/phase.dart';
import 'package:quizz_app/models/theme.dart';
import 'package:quizz_app/services/phase.api.dart';
import 'package:quizz_app/services/theme.api.dart';
import 'package:quizz_app/services/answer.api.dart';

class ThemeProvider with ChangeNotifier {
  final ThemeApiService _themeApi = ThemeApiService();
  final PhaseApiService _phaseApi = PhaseApiService();
  final AnswerApiService _answerApi = AnswerApiService();

  List<ThemeModel> _themes = [];
  List<PhaseModel> _phases = [];
  List<AnswerModel> _answers = [];

  List<ThemeModel> get themes => _themes;
  List<PhaseModel> get phases => _phases;
  List<AnswerModel> get answers => _answers;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  /// -------------------------------
  /// FETCH
  /// -------------------------------
  Future<void> fetchAll(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Récupération des thèmes et phases en parallèle
      final results = await Future.wait([
        _themeApi.getThemes(),
        _phaseApi.getPhases(),
      ]);

      _themes = results[0] as List<ThemeModel>;
      _phases = results[1] as List<PhaseModel>;

      // Récupération des réponses de l'utilisateur par thème et phase en parallèle
      final answerFutures = _themes.map(
        (theme) => _answerApi.getUserAnswers(
          userId,
          themeId: theme.id,
          phaseId: theme.phaseId,
        ),
      ).toList();

      final answersLists = await Future.wait(answerFutures);
      _answers = answersLists.expand((list) => list).toList();
    } catch (e) {
      _errorMessage = "Erreur lors du chargement des données : $e";
      debugPrint("❌ $_errorMessage");
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchThemes() async => _fetchData(_themeApi.getThemes, _themes);
  Future<void> fetchPhases() async => _fetchData(_phaseApi.getPhases, _phases);

  Future<void> _fetchData<T>(
      Future<List<T>> Function() fetchFunc, List<T> targetList) async {
    try {
      final result = await fetchFunc();
      targetList
        ..clear()
        ..addAll(result);
      notifyListeners();
    } catch (e) {
      debugPrint("❌ Erreur fetchData: $e");
    }
  }

  /// -------------------------------
  /// CRUD THEMES
  /// -------------------------------
  Future<void> addTheme(ThemeModel theme) async {
    try {
      await _themeApi.addTheme(theme);
      await fetchThemes();
    } catch (e) {
      debugPrint("❌ Erreur addTheme: $e");
    }
  }

  Future<void> updateTheme(ThemeModel theme) async {
    try {
      await _themeApi.updateTheme(theme);
      final index = _themes.indexWhere((t) => t.id == theme.id);
      if (index != -1) _themes[index] = theme;
      notifyListeners();
    } catch (e) {
      debugPrint("❌ Erreur updateTheme: $e");
    }
  }

  Future<void> deleteTheme(String themeId) async {
    try {
      await _themeApi.deleteTheme(themeId as ThemeModel);
      _themes.removeWhere((t) => t.id == themeId);
      notifyListeners();
    } catch (e) {
      debugPrint("❌ Erreur deleteTheme: $e");
    }
  }

  /// -------------------------------
  /// LOCK THEME & SCORE
  /// -------------------------------
  Future<void> lockTheme(String themeId, int score) async {
    try {
      final index = _themes.indexWhere((t) => t.id == themeId);
      if (index == -1) return;

      final theme = _themes[index];
      theme.isLocked = true;
      theme.userScore = score;

      await _themeApi.updateTheme(theme);
      _themes[index] = theme; // assure la mise à jour locale
      notifyListeners();

      debugPrint("🔒 Thème ${theme.title} verrouillé, score: $score");
    } catch (e) {
      debugPrint("❌ Erreur lockTheme: $e");
    }
  }

  /// -------------------------------
  /// UTILITIES
  /// -------------------------------
  bool isThemeCompleted(String themeId) =>
      _answers.any((a) => a.themeId == themeId);

  bool isPhaseCompleted(String phaseId) =>
      _answers.any((a) => a.phaseId == phaseId);

  bool isThemeLocked(String themeId) {
    final theme = _themes.firstWhere(
      (t) => t.id == themeId,
      orElse: () => ThemeModel(id: '', phaseId: '', title: ''),
    );
    return theme.isLocked;
  }

  int getThemeScore(String themeId) {
    final theme = _themes.firstWhere(
      (t) => t.id == themeId,
      orElse: () => ThemeModel(id: '', phaseId: '', title: ''),
    );
    return theme.userScore ?? 0;
  }

  /// -------------------------------
  /// DEBUG
  /// -------------------------------
  void debugThemes() {
    for (var t in _themes) {
      debugPrint(
          "Theme ${t.id} - ${t.title} | locked=${t.isLocked} | score=${t.userScore}");
    }
  }
}
