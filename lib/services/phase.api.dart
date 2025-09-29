import 'package:dio/dio.dart';
import 'package:quizz_app/models/phase.dart';

class PhaseApiService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'http://127.0.0.1:8000/api',
      headers: {'Content-Type': 'application/json'},
    ),
  );

  /// Récupère toutes les phases
  Future<List<PhaseModel>> getPhases() async {
    final response = await _dio.get("/phases");

    if (response.statusCode == 200) {
      final data = response.data;

      // Si l'API renvoie directement une liste
      if (data is List) {
        return data
            .map((e) => PhaseModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      // Si l'API renvoie un objet avec une clé "data"
      if (data is Map<String, dynamic> && data.containsKey("data")) {
        final List<dynamic> list = data["data"];
        return list
            .map((e) => PhaseModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      throw Exception("Format de réponse inattendu: $data");
    } else {
      throw Exception("Erreur API: ${response.statusCode}");
    }
  }

  /// Ajoute une nouvelle phase
  Future<void> addPhase(PhaseModel phase) async {
    try {
      await _dio.post('/phases', data: phase.toJson());
    } catch (e) {
      print("Erreur lors de l'envoi : $e");
    }
  }

  /// Met à jour une phase existante
  Future<void> updatePhase(PhaseModel phase) async {
    try {
      final response = await _dio.put(
        '/phases/${phase.id}',
        data: phase.toJson(),
      );

      print("Phase modifier : ${response.data}");
      // if (response.statusCode == 200) {
      // } else {
      //   print("Erreur API : ${response.statusCode} - ${response.data}");
      // }
    } catch (e) {
      print("Erreur lors de l'envoi : $e");
    }
  }

  /// Supprime une phase
  Future<void> deletePhase(PhaseModel phase) async {
    try {
      final response = await _dio.delete(
        '/phases/${phase.id}',
        data: phase.toJson(),
      );

      print("Phase modifier : ${response.data}");
    } catch (e) {
      print("Erreur lors de l'envoi : $e");
    }
  }
}
