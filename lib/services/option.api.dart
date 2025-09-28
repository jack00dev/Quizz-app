import 'package:dio/dio.dart';
import 'package:quizz_app/models/option.dart';

class OptionApiService {
  final Dio _dio = Dio(BaseOptions(baseUrl: 'http://127.0.0.1:8000/api'));

  Future<List<OptionModel>> getOptions() async {
    try {
      final response = await _dio.get('/options');
      print(response);
      return (response.data as List)
          .map((option) => OptionModel.fromJson(option))
          .toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> addOption(OptionModel option) async {
    try {
      await _dio.post('/options', data: option.toJson());
    } catch (e) {
      print("Erreur lors de l'envoi : $e");
    }
  }

  Future<void> updateOption(OptionModel option) async {
    try {
      final response = await _dio.put('/options/${option.id}', data: option.toJson());

      print("Option modifier : ${response.data}");
      // if (response.statusCode == 200) {
      // } else {
      //   print("Erreur API : ${response.statusCode} - ${response.data}");
      // }
    } catch (e) {
      print("Erreur lors de l'envoi : $e");
    }
  }

  Future<void> deleteOption(OptionModel option) async {
    try {
      final response = await _dio.delete('/options/${option.id}', data: option.toJson());

      print("Option modifier : ${response.data}");
    } catch (e) {
      print("Erreur lors de l'envoi : $e");
    }
  }
}
