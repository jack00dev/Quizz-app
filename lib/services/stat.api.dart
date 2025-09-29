import 'package:dio/dio.dart';

class StatApiService {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'http://127.0.0.1:8000/api', // Remplace par ton IP locale si besoin
    headers: {'Content-Type': 'application/json'},
  ));

  // GET /users/{userId}/stats/total
  Future<Map<String, dynamic>?> getUserTotal(String userId) async {
    try {
      final response = await _dio.get('/users/$userId/stats/total');
      if (response.statusCode == 200 && response.data is Map<String, dynamic>) {
        return response.data;
      }
    } catch (e) {
      print("❌ Erreur getUserTotal: $e");
    }
    return null;
  }

  // GET /users/{userId}/stats/phases
  Future<List<Map<String, dynamic>>> getUserPhases(String userId) async {
    try {
      final response = await _dio.get('/users/$userId/stats/phases');
      if (response.statusCode == 200 && response.data['phases'] is List) {
        return List<Map<String, dynamic>>.from(response.data['phases']);
      }
    } catch (e) {
      print("❌ Erreur getUserPhases: $e");
    }
    return [];
  }

  // GET /users/{userId}/stats/phases/{phaseId}
  Future<Map<String, dynamic>?> getUserPhase(String userId, String phaseId) async {
    try {
      final response = await _dio.get('/users/$userId/stats/phases/$phaseId');
      if (response.statusCode == 200 && response.data is Map<String, dynamic>) {
        return response.data;
      }
    } catch (e) {
      print("❌ Erreur getUserPhase: $e");
    }
    return null;
  }

  // GET /users/{userId}/stats/themes
  Future<List<Map<String, dynamic>>> getUserThemes(String userId) async {
    try {
      final response = await _dio.get('/users/$userId/stats/themes');
      if (response.statusCode == 200 && response.data['themes'] is List) {
        return List<Map<String, dynamic>>.from(response.data['themes']);
      }
    } catch (e) {
      print("❌ Erreur getUserThemes: $e");
    }
    return [];
  }

  // GET /phases
  Future<List<Map<String, dynamic>>> getPhases() async {
    try {
      final response = await _dio.get('/phases');
      if (response.statusCode == 200 && response.data is List) {
        return List<Map<String, dynamic>>.from(response.data);
      }
    } catch (e) {
      print("❌ Erreur getPhases: $e");
    }
    return [];
  }

  // GET /themes
  Future<List<Map<String, dynamic>>> getThemes() async {
    try {
      final response = await _dio.get('/themes');
      if (response.statusCode == 200 && response.data is List) {
        return List<Map<String, dynamic>>.from(response.data);
      }
    } catch (e) {
      print("❌ Erreur getThemes: $e");
    }
    return [];
  }

  // GET /users/{userId}/answers
  Future<List<Map<String, dynamic>>> getUserAnswers(String userId) async {
    try {
      final response = await _dio.get('/users/$userId/answers');
      if (response.statusCode == 200 && response.data is List) {
        return List<Map<String, dynamic>>.from(response.data);
      }
    } catch (e) {
      print("❌ Erreur getUserAnswers: $e");
    }
    return [];
  }
}