import 'package:flutter/material.dart';
import 'package:quizz_app/models/user.dart';
import 'package:quizz_app/services/user.api.dart';

class UserProvider with ChangeNotifier {
  final UserApiService _apiService = UserApiService();
  List<UserModel> _users = [];
  UserModel? _currentUser;

  List<UserModel> get users => _users;
  UserModel? get user => _currentUser;

  void setUser(UserModel user) {
    _currentUser = user;
    notifyListeners();
  }

  Future<void> fetchUsers() async {
    _users = await _apiService.getUsers();
    notifyListeners();
  }

  Future<void> addUser(UserModel user) async {
    await _apiService.addUser(user);
    notifyListeners();
  }

  Future<void> updateUser(UserModel user) async {
    await _apiService.updateUser(user);
    notifyListeners();
  }

  Future<void> deleteUser(UserModel user) async {
    await _apiService.deleteUser(user);
    fetchUsers();
  }
}
