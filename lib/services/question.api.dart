import 'package:dio/dio.dart';
import 'package:quizz_app/models/question.dart';

class QuestionApiService {
  final Dio _dio = Dio(BaseOptions(baseUrl: 'http://127.0.0.1:8000/api'));


  Future<List<QuestionModel>> getQuestions() async {
    try {
      final response = await _dio.get('/questions');
      print(response);
      return (response.data as List)
          .map((question) => QuestionModel.fromJson(question))
          .toList();
    } catch (e) {
      return [];
    }
  }

  

  Future<void> addQuestion(QuestionModel question) async {
    try {
      await _dio.post('/questions', data: question.toJson());
    } catch (e) {
      print("Erreur lors de l'envoi : $e");
    }
  }

  Future<void> updateQuestion(QuestionModel question) async {
    try {
      final response = await _dio.put(
        '/questions/${question.id}',
        data: question.toJson(),
      );

      print("Question modifier : ${response.data}");
      // if (response.statusCode == 200) {
      // } else {
      //   print("Erreur API : ${response.statusCode} - ${response.data}");
      // }
    } catch (e) {
      print("Erreur lors de l'envoi : $e");
    }
  }

  Future<void> deleteQuestion(QuestionModel question) async {
    try {
      final response = await _dio.delete(
        '/questions/${question.id}',
        data: question.toJson(),
      );

      print("Question modifier : ${response.data}");
    } catch (e) {
      print("Erreur lors de l'envoi : $e");
    }
  }
}
