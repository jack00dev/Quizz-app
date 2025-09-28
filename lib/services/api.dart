import 'package:dio/dio.dart';
import 'package:quizz_app/models/user.dart';

class ApiService {
  // String token = "mytoken" ;
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'http://127.0.0.1:8000/api',
      headers: {
        'Content-Type': 'application/json',
        // 'Authorization': 'Bearer $token'
      },
    ),
  );

  // get Tasks : READ
  Future<List<UserModel>> getUsers() async {
    try {
      final response = await _dio.get('/users');
      print(response.data); // pour vérifier la structure

      final List<dynamic> rawList = response.data['data'];
      return rawList.map((user) => UserModel.fromJson(user)).toList();
    } catch (e) {
      print("Erreur getUsers: $e");
      return [];
    }
  }

  // Add a new Task
  Future<void> addUser(UserModel user) async {
    try {
      await _dio.post('/register', data: user.toJson());
    } catch (e) {
      print("Erreur lors de l'envoi : $e");
    }
  }

  Future<void> updateUser(UserModel user) async {
    try {
      final response = await _dio.put('/users/${user.id}', data: user.toJson());

      print("Utilisateur modifier : ${response.data}");
      // if (response.statusCode == 200) {
      // } else {
      //   print("Erreur API : ${response.statusCode} - ${response.data}");
      // }
    } catch (e) {
      print("Erreur lors de l'envoi : $e");
    }
  }

  Future<void> deleteUser(UserModel user) async {
    try {
      final response = await _dio.delete(
        '/users/${user.id}',
        data: user.toJson(),
      );

      print("Utilisateur modifier : ${response.data}");
    } catch (e) {
      print("Erreur lors de l'envoi : $e");
    }
  }
}
