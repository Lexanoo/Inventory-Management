import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/database_service.dart';

class AuthProvider with ChangeNotifier {
  UserModel? _currentUser;
  bool _isAuthenticated = false;

  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _isAuthenticated;

  Future<bool> login(String email, String password) async {
    try {
      final user = await DatabaseService.instance.getUserByEmail(email);
      if (user != null && user.password == password) {
        _currentUser = user;
        _isAuthenticated = true;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  Future<bool> signup(String email, String password, String name) async {
    try {
      final existingUser = await DatabaseService.instance.getUserByEmail(email);
      if (existingUser != null) {
        return false; // User already exists
      }

      final newUser = UserModel(
        email: email,
        password: password,
        name: name,
        createdAt: DateTime.now(),
      );

      await DatabaseService.instance.createUser(newUser);
      _currentUser = newUser;
      _isAuthenticated = true;
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  void logout() {
    _currentUser = null;
    _isAuthenticated = false;
    notifyListeners();
  }
}

