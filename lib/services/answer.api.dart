import 'package:dio/dio.dart';
import 'package:quizz_app/models/answer.dart';

class AnswerApiService {
  final Dio _dio;

  AnswerApiService({String? baseUrl})
      : _dio = Dio(
          BaseOptions(
            baseUrl: baseUrl ?? 'http://127.0.0.1:8000/api', // Android Emulator
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 10),
            headers: {'Content-Type': 'application/json'},
          ),
        );

  final String _endpoint = '/answers';

  /// 📌 Helper : convertit une réponse API en `List<AnswerModel>`
  List<AnswerModel> _parseList(dynamic data) {
    if (data is List) {
      return data.map((json) => AnswerModel.fromJson(json)).toList();
    } else if (data is Map<String, dynamic> && data['data'] is List) {
      return (data['data'] as List)
          .map((json) => AnswerModel.fromJson(json))
          .toList();
    }
    return [];
  }

  /// 👤 Récupérer toutes les réponses d’un utilisateur
  Future<List<AnswerModel>> getUserAnswers(
    String userId, {
    String? themeId,
    String? phaseId,
  }) async {
    try {
      final response = await _dio.get(
        '$_endpoint/user/$userId',
        queryParameters: {
          if (themeId != null) 'theme_id': themeId,
          if (phaseId != null) 'phase_id': phaseId,
        },
      );
      return _parseList(response.data);
    } on DioException catch (e) {
      print("❌ getUserAnswers DioError: ${e.message}");
      return [];
    } catch (e) {
      print("❌ getUserAnswers Unexpected: $e");
      return [];
    }
  }

  /// 🔄 Récupérer toutes les réponses
  Future<List<AnswerModel>> getAnswers() async => _fetchList(_endpoint);

  /// ➕ Ajouter une réponse
  Future<AnswerModel?> addAnswer(AnswerModel answer) async {
    try {
      final response = await _dio.post(_endpoint, data: answer.toJson());
      if (response.statusCode == 200 || response.statusCode == 201) {
        return AnswerModel.fromJson(response.data);
      }
    } on DioException catch (e) {
      print("❌ addAnswer DioError: ${e.message}");
    } catch (e) {
      print("❌ addAnswer Unexpected: $e");
    }
    return null;
  }

  /// ✏️ Mettre à jour une réponse
  Future<AnswerModel?> updateAnswer(AnswerModel answer) async {
    if (answer.id.isEmpty) return null;
    try {
      final response =
          await _dio.put('$_endpoint/${answer.id}', data: answer.toJson());
      if (response.statusCode == 200) {
        return AnswerModel.fromJson(response.data);
      }
    } catch (e) {
      print("❌ updateAnswer: $e");
    }
    return null;
  }

  /// 🗑 Supprimer une réponse
  Future<bool> deleteAnswer(String id) async {
    if (id.isEmpty) return false;
    try {
      final response = await _dio.delete('$_endpoint/$id');
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      print("❌ deleteAnswer: $e");
      return false;
    }
  }

  /// ❓ Récupérer les réponses d’une question
  Future<List<AnswerModel>> getAnswersByQuestion(String questionId) async =>
      _fetchList('$_endpoint/question/$questionId');

  /// 🔧 Utilitaire interne
  Future<List<AnswerModel>> _fetchList(String url) async {
    try {
      final response = await _dio.get(url);
      return _parseList(response.data);
    } catch (e) {
      print("❌ _fetchList($url): $e");
      return [];
    }
  }
}
