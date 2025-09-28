import 'package:flutter/material.dart';
import 'package:quizz_app/models/user.dart';
import 'package:quizz_app/services/auth.api.dart';

class AuthProvider with ChangeNotifier {
  final AuthApiService _apiService = AuthApiService();

  UserModel? _currentUser;
  String? _token;
  bool _isNewUser = false;

  UserModel? get currentUser => _currentUser;
  String? get token => _token;
  bool get isNewUser => _isNewUser;

  /// LOGIN
  Future<Map<String, dynamic>?> login(UserModel user) async {
    final response = await _apiService.login(user);

    if (response != null && response['user'] != null) {
      _currentUser = response['user'] as UserModel;
      _token = response['token'] as String?;
      _isNewUser = response['isNew'] as bool? ?? false;
      notifyListeners();
      return response;
    }
    return null;
  }

  /// REGISTER
  Future<bool> register(UserModel user) async {
    final response = await _apiService.register(user);

    if (response != null && response['user'] != null) {
      _currentUser = response['user'] as UserModel;
      _token = response['token'] as String?;
      notifyListeners();
      return true;
    }
    return false;
  }

  /// UPDATE USER
  Future<bool> updateUser(UserModel user) async {
    final updatedUser = await _apiService.updateUser(user);

    if (updatedUser != null) {
      _currentUser = updatedUser;
      notifyListeners();
      return true;
    }
    return false;
  }

  /// LOGOUT
  Future<void> logout() async {
    if (_token != null) {
      await _apiService.logout(_token!);
    }
    _currentUser = null;
    _token = null;
    _isNewUser = false;
    notifyListeners();
  }

  /// Vérifie si un utilisateur est connecté
  bool get isAuthenticated => _currentUser != null && _token != null;
}
