import 'package:dio/dio.dart';
import 'package:quizz_app/models/answer.dart';

class AnswerApiService {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'http://127.0.0.1:8000/api',
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
    headers: {'Content-Type': 'application/json'},
  ));

  final String _endpoint = '/answers';

  /// 🔄 Récupérer toutes les réponses
  Future<List<AnswerModel>> getAnswers() async {
    try {
      final response = await _dio.get(_endpoint);
      if (response.statusCode == 200 && response.data is List) {
        return (response.data as List)
            .map((json) => AnswerModel.fromJson(json))
            .toList();
      }
      print("⚠️ Réponse inattendue getAnswers: ${response.statusCode}");
      return [];
    } catch (e) {
      print("❌ Erreur getAnswers: $e");
      return [];
    }
  }

  /// ➕ Ajouter une réponse
  Future<AnswerModel?> addAnswer(AnswerModel answer) async {
    try {
      final response = await _dio.post(_endpoint, data: answer.toJson());
      if (response.statusCode == 201 || response.statusCode == 200) {
        return AnswerModel.fromJson(response.data);
      }
      print("⚠️ Échec addAnswer: ${response.statusCode}");
      return null;
    } catch (e) {
      print("❌ Erreur addAnswer: $e");
      return null;
    }
  }

  /// ✏️ Mettre à jour une réponse
  Future<AnswerModel?> updateAnswer(AnswerModel answer) async {
    if (answer.id == null || answer.id!.isEmpty) {
      print("⚠️ ID manquant pour updateAnswer");
      return null;
    }

    try {
      final response = await _dio.put('$_endpoint/${answer.id}', data: answer.toJson());
      if (response.statusCode == 200) {
        return AnswerModel.fromJson(response.data);
      }
      print("⚠️ Échec updateAnswer: ${response.statusCode}");
      return null;
    } catch (e) {
      print("❌ Erreur updateAnswer: $e");
      return null;
    }
  }

  /// 🗑 Supprimer une réponse
  Future<bool> deleteAnswer(String id) async {
    if (id.isEmpty) {
      print("⚠️ ID vide pour deleteAnswer");
      return false;
    }

    try {
      final response = await _dio.delete('$_endpoint/$id');
      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      print("❌ Erreur deleteAnswer: $e");
      return false;
    }
  }

  /// 👤 Récupérer les réponses d’un utilisateur
  Future<List<AnswerModel>> getAnswersByUser(String userId) async {
    try {
      final response = await _dio.get('$_endpoint/user/$userId');
      if (response.statusCode == 200 && response.data is List) {
        return (response.data as List)
            .map((json) => AnswerModel.fromJson(json))
            .toList();
      }
      print("⚠️ Réponse inattendue getAnswersByUser: ${response.statusCode}");
      return [];
    } catch (e) {
      print("❌ Erreur getAnswersByUser: $e");
      return [];
    }
  }

  /// ❓ Récupérer les réponses d’une question
  Future<List<AnswerModel>> getAnswersByQuestion(String questionId) async {
    try {
      final response = await _dio.get('$_endpoint/question/$questionId');
      if (response.statusCode == 200 && response.data is List) {
        return (response.data as List)
            .map((json) => AnswerModel.fromJson(json))
            .toList();
      }
      print("⚠️ Réponse inattendue getAnswersByQuestion: ${response.statusCode}");
      return [];
    } catch (e) {
      print("❌ Erreur getAnswersByQuestion: $e");
      return [];
    }
  }

  Future getUserAnswers(String userId) async {}
}