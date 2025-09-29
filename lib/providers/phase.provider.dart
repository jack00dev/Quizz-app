import 'package:flutter/material.dart';
import 'package:quizz_app/models/phase.dart';
import 'package:quizz_app/services/phase.api.dart';

class PhaseProvider with ChangeNotifier {
  final PhaseApiService _apiService = PhaseApiService();

  final List<PhaseModel> _phases = [];
  List<PhaseModel> get phases => List.unmodifiable(_phases);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  /// Récupérer toutes les phases depuis l'API
  Future<void> fetchPhases() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _apiService.getPhases();

      _phases
        ..clear()
        ..addAll(result);
    } catch (e) {
      _errorMessage = "Erreur lors du chargement des phases : $e";
      debugPrint("❌ $_errorMessage");
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Ajouter une phase
  Future<void> addPhase(PhaseModel phase) async {
    try {
      await _apiService.addPhase(phase);
      await fetchPhases();
    } catch (e) {
      debugPrint("❌ Erreur addPhase: $e");
    }
  }

  /// Mettre à jour une phase
  Future<void> updatePhase(PhaseModel phase) async {
    try {
      await _apiService.updatePhase(phase);
      await fetchPhases();
    } catch (e) {
      debugPrint("❌ Erreur updatePhase: $e");
    }
  }

  /// Supprimer une phase
  Future<void> deletePhase(PhaseModel phase) async {
    try {
      await _apiService.deletePhase(phase);
      await fetchPhases();
    } catch (e) {
      debugPrint("❌ Erreur deletePhase: $e");
    }
  }

  /// Obtenir une phase par son ID
  PhaseModel? getPhaseById(String id) {
    try {
      return _phases.firstWhere((p) => p.id == id);
    } catch (_) {
      return PhaseModel(
        id: id,
        title: 'Phase inconnue',
        description: '',
        pointsPerQuestion: 0,
        niveau: '',
      );
    }
  }
}
