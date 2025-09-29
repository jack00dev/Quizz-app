import 'package:flutter/material.dart';
import 'package:quizz_app/models/phase.dart';
import 'package:quizz_app/models/theme.dart';
import 'package:quizz_app/models/answer.dart';
import 'package:quizz_app/services/stat.api.dart';

class StatProvider with ChangeNotifier {
  final StatApiService _apiService = StatApiService();

  List<PhaseModel> _phases = [];
  List<ThemeModel> _themes = [];
  List<AnswerModel> _answers = [];

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<PhaseModel> get phases => _phases;
  List<ThemeModel> get themes => _themes;
  List<AnswerModel> get answers => _answers;

  /// 🔄 Chargement des données utilisateur
  Future<void> fetchUserStats(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final rawPhases = await _apiService.getPhases();
      final rawThemes = await _apiService.getThemes();
      final rawAnswers = await _apiService.getUserAnswers(userId);

      _phases = rawPhases.map((e) => PhaseModel.fromJson(e)).toList();
      _themes = rawThemes.map((e) => ThemeModel.fromJson(e)).toList();
      _answers = rawAnswers.map((e) => AnswerModel.fromJson(e)).toList();

      // ⚡ Calculer automatiquement les scores par phase et thème
      _computeScores();
    } catch (e) {
      debugPrint("❌ Erreur fetchUserStats: $e");
    }

    _isLoading = false;
    notifyListeners();
  }

  /// 📊 Statistiques globales
  int get totalPhases => _phases.length;
  int get totalThemes => _themes.length;
  int get totalScore => _answers.fold(0, (sum, a) => sum + a.score);
  int get totalQuestions => _answers.fold(0, (sum, a) => sum + a.total);
  double get successRate => totalQuestions == 0 ? 0.0 : totalScore / totalQuestions;

  /// ✅ Phases et thèmes visités
  Set<String> get visitedPhaseIds => _answers.map((a) => a.phaseId).toSet();
  Set<String> get visitedThemeIds => _answers.map((a) => a.themeId).toSet();
  int get visitedPhasesCount => visitedPhaseIds.length;
  int get visitedThemesCount => visitedThemeIds.length;

  /// 🏗 Map interne pour stocker les scores calculés
  final Map<String, Map<String, int>> _phaseThemeScores = {};

  /// ⚡ Calculer les scores par phase et thème à partir des réponses
  void _computeScores() {
    _phaseThemeScores.clear();

    for (var answer in _answers) {
      final phaseId = answer.phaseId;
      final themeId = answer.themeId;
      final score = answer.score;

      _phaseThemeScores.putIfAbsent(phaseId, () => {});
      _phaseThemeScores[phaseId]!.update(themeId, (value) => value + score, ifAbsent: () => score);
    }
  }

  /// 📈 Progression par phase
  Map<String, double> getPhaseProgress(String phaseId) {
    final filtered = _answers.where((a) => a.phaseId == phaseId);
    final total = filtered.fold(0, (sum, a) => sum + a.total);
    final score = filtered.fold(0, (sum, a) => sum + a.score);
    return {
      'score': score.toDouble(),
      'total': total.toDouble(),
      'percentage': total == 0 ? 0.0 : score / total,
    };
  }

  /// 📈 Progression par thème
  Map<String, double> getThemeProgress(String themeId) {
    final filtered = _answers.where((a) => a.themeId == themeId);
    final total = filtered.fold(0, (sum, a) => sum + a.total);
    final score = filtered.fold(0, (sum, a) => sum + a.score);
    return {
      'score': score.toDouble(),
      'total': total.toDouble(),
      'percentage': total == 0 ? 0.0 : score / total,
    };
  }

  /// 🧮 Regroupement des scores par phase et thème
  Map<String, Map<String, int>> getScoresByPhase() {
    return _phaseThemeScores;
  }

  /// 🏆 Score maximum pour un thème
  int getMaxScoreForTheme(String themeId) {
    final scores = _answers.where((a) => a.themeId == themeId).map((a) => a.score);
    return scores.isEmpty ? 0 : scores.reduce((a, b) => a > b ? a : b);
  }

  /// 🎯 Total maximum pour un thème
  int getMaxTotalForTheme(String themeId) {
    final totals = _answers.where((a) => a.themeId == themeId).map((a) => a.total);
    return totals.isEmpty ? 0 : totals.reduce((a, b) => a > b ? a : b);
  }

  /// ✅ Ajouter une nouvelle réponse (incrémenter automatiquement)
  void addAnswer(AnswerModel answer) {
    _answers.add(answer);

    // Mettre à jour les scores par phase et thème
    final phaseId = answer.phaseId;
    final themeId = answer.themeId;
    final score = answer.score;

    _phaseThemeScores.putIfAbsent(phaseId, () => {});
    _phaseThemeScores[phaseId]!.update(themeId, (value) => value + score, ifAbsent: () => score);

    notifyListeners();
  }
}
