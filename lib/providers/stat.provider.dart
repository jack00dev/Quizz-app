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

  List<PhaseModel> get phases => _phases;
  List<ThemeModel> get themes => _themes;
  List<AnswerModel> get answers => _answers;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  /// Charge toutes les statistiques pour un utilisateur donné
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
    } catch (e) {
      debugPrint("❌ Erreur fetchUserStats: $e");
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Score global
  int get totalScore => _answers.fold(0, (sum, a) => sum + a.score);
  int get totalQuestions => _answers.fold(0, (sum, a) => sum + a.total);
  double get successRate {
    final total = totalQuestions;
    return total == 0 ? 0.0 : totalScore / total;
  }

  /// Phases visitées
  Set<String> get visitedPhaseIds => _answers.map((a) => a.phaseId).toSet();

  /// Thèmes visités
  Set<String> get visitedThemeIds => _answers.map((a) => a.themeId).toSet();

  /// Statistiques par phase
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

  /// Statistiques par thème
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

  /// Score maximum pour un thème
  int getMaxScoreForTheme(String themeId) {
    final filtered = _answers.where((a) => a.themeId == themeId);
    if (filtered.isEmpty) return 0;
    return filtered.map((a) => a.score).reduce((a, b) => a > b ? a : b);
  }

  /// Total maximum pour un thème
  int getMaxTotalForTheme(String themeId) {
    final filtered = _answers.where((a) => a.themeId == themeId);
    if (filtered.isEmpty) return 0;
    return filtered.map((a) => a.total).reduce((a, b) => a > b ? a : b);
  }
}