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

  /// Récupérer toutes les données nécessaires
  Future<void> fetchAll(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final rawThemes = await _themeApi.getThemes();
      final rawPhases = await _phaseApi.getPhases();
      final rawAnswers = await _answerApi.getUserAnswers(userId);

      _themes = rawThemes.map((e) => ThemeModel.fromJson(e as Map<String, dynamic>)).toList();
      _phases = rawPhases.map((e) => PhaseModel.fromJson(e as Map<String, dynamic>)).toList();
      _answers = rawAnswers.map((e) => AnswerModel.fromJson(e as Map<String, dynamic>)).toList();
    } catch (e) {
      _errorMessage = "Erreur lors du chargement des données : $e";
      debugPrint("❌ $errorMessage");
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Ajouter un thème
  Future<void> addTheme(ThemeModel theme) async {
    try {
      await _themeApi.addTheme(theme);
      await fetchThemes();
    } catch (e) {
      debugPrint("❌ Erreur addTheme: $e");
    }
  }

  /// Mettre à jour un thème
  Future<void> updateTheme(ThemeModel theme) async {
    try {
      await _themeApi.updateTheme(theme);
      await fetchThemes();
    } catch (e) {
      debugPrint("❌ Erreur updateTheme: $e");
    }
  }

  /// Supprimer un thème
  Future<void> deleteTheme(ThemeModel theme) async {
    try {
      await _themeApi.deleteTheme(theme);
      await fetchThemes();
    } catch (e) {
      debugPrint("❌ Erreur deleteTheme: $e");
    }
  }

  /// Récupérer uniquement les thèmes
  Future<void> fetchThemes() async {
    try {
      final rawThemes = await _themeApi.getThemes();
      _themes = rawThemes.map((e) => ThemeModel.fromJson(e as Map<String, dynamic>)).toList();
      notifyListeners();
    } catch (e) {
      debugPrint("❌ Erreur fetchThemes: $e");
    }
  }

  /// Récupérer uniquement les phases
  Future<void> fetchPhases() async {
    try {
      final rawPhases = await _phaseApi.getPhases();
      _phases = rawPhases.map((e) => PhaseModel.fromJson(e as Map<String, dynamic>)).toList();
      notifyListeners();
    } catch (e) {
      debugPrint("❌ Erreur fetchPhases: $e");
    }
  }

  /// Vérifie si un thème est complété
  bool isThemeCompleted(String themeId) {
    if (themeId.isEmpty || _answers.isEmpty) return false;
    return _answers.any((a) => a.themeId == themeId);
  }

  /// Vérifie si une phase est complétée
  bool isPhaseCompleted(String phaseId) {
    if (phaseId.isEmpty || _answers.isEmpty) return false;
    return _answers.any((a) => a.phaseId == phaseId);
  }

  /// Score max pour un thème
  int getMaxScore(String themeId) {
    final filtered = _answers.where((a) => a.themeId == themeId);
    return filtered.isEmpty ? 0 : filtered.map((a) => a.score).reduce((a, b) => a > b ? a : b);
  }

  /// Total max pour un thème
  int getMaxTotal(String themeId) {
    final filtered = _answers.where((a) => a.themeId == themeId);
    return filtered.isEmpty ? 0 : filtered.map((a) => a.total).reduce((a, b) => a > b ? a : b);
  }
}