import 'package:dio/dio.dart';
import 'package:quizz_app/models/theme.dart';

class ThemeApiService {
  final Dio _dio = Dio(BaseOptions(baseUrl: 'http://127.0.0.1:8000/api'));

  Future<List<ThemeModel>> getThemes() async {
    try {
      final response = await _dio.get('/themes');
      print(response);
      return (response.data as List)
          .map((theme) => ThemeModel.fromJson(theme))
          .toList();
    } catch (e) {
      return [];
    }
  }
  

  Future<void> addTheme(ThemeModel theme) async {
    try {
      await _dio.post('/themes', data: theme.toJson());
    } catch (e) {
      print("Erreur lors de l'envoi : $e");
    }
  }

  Future<void> updateTheme(ThemeModel theme) async {
    try {
      final response = await _dio.put('/themes/${theme.id}', data: theme.toJson());

      print("Thème modifier : ${response.data}");
      // if (response.statusCode == 200) {
      // } else {
      //   print("Erreur API : ${response.statusCode} - ${response.data}");
      // }
    } catch (e) {
      print("Erreur lors de l'envoi : $e");
    }
  }

  Future<void> deleteTheme(ThemeModel theme) async {
    try {
      final response = await _dio.delete('/themes/${theme.id}', data: theme.toJson());

      print("Thème modifier : ${response.data}");
    } catch (e) {
      print("Erreur lors de l'envoi : $e");
    }
  }
}
