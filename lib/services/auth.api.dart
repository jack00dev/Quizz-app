import 'package:dio/dio.dart';
import 'package:quizz_app/models/user.dart';

class AuthApiService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'http://127.0.0.1:8000/api',
      headers: {
        'Content-Type': 'application/json',
      },
    ),
  );

  /// LOGIN
  /// Retourne :
  /// - UserModel si succès
  /// - isNew = true si nouvel utilisateur créé
  /// - null si erreur
  Future<Map<String, dynamic>?> login(UserModel user) async {
    try {
      final response = await _dio.post('/login', data: {
        'email': user.email,
      });

      if (response.statusCode == 200) {
        // La réponse contient 'user', 'is_new' et 'token'
        final data = response.data;
        return {
          'user': UserModel.fromJson(data['user']),
          'isNew': data['is_new'] ?? false,
          'token': data['token'] ?? "",
        };
      }
      return null;
    } catch (e) {
      print("Erreur de connexion: $e");
      return null;
    }
  }

  /// REGISTER
  /// Crée un utilisateur (Laravel attend 'name' et 'email')
  Future<Map<String, dynamic>?> register(UserModel user) async {
    try {
      final response = await _dio.post('/register', data: user.toJson());

      if (response.statusCode == 201) {
        final data = response.data;
        return {
          'user': UserModel.fromJson(data['user']),
          'token': data['token'] ?? "",
        };
      }
      return null;
    } catch (e) {
      print("Erreur lors de l'inscription: $e");
      return null;
    }
  }

  /// GET ALL USERS
  Future<List<UserModel>> getUsers() async {
    try {
      final response = await _dio.get('/users');
      if (response.statusCode == 200) {
        return (response.data as List)
            .map((user) => UserModel.fromJson(user))
            .toList();
      }
      return [];
    } catch (e) {
      print("Erreur getUsers: $e");
      return [];
    }
  }

  /// UPDATE USER
  Future<UserModel?> updateUser(UserModel user) async {
    try {
      final response = await _dio.put('/users/${user.id}', data: user.toJson());
      if (response.statusCode == 200) {
        return UserModel.fromJson(response.data);
      }
      return null;
    } catch (e) {
      print("Erreur updateUser: $e");
      return null;
    }
  }

  /// LOGOUT
  Future<bool> logout(String token) async {
    try {
      final response = await _dio.post(
        '/logout',
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
        ),
      );
      return response.statusCode == 200;
    } catch (e) {
      print("Erreur logout: $e");
      return false;
    }
  }
}