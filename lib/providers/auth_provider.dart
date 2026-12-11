import 'package:flutter/material.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _user;
  bool _isLoading = false;

  UserModel? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get isLoading => _isLoading;

  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    setLoading(true);
    await Future.delayed(const Duration(seconds: 1)); // Mock / Firebase Auth entegrasyonu
    _user = UserModel(uid: 'user_123', email: email, name: 'Ahmet');
    setLoading(false);
    return true;
  }

  Future<bool> signUp(String name, String email, String password) async {
    setLoading(true);
    await Future.delayed(const Duration(seconds: 1));
    _user = UserModel(uid: 'user_123', email: email, name: name);
    setLoading(false);
    return true;
  }

  void logout() {
    _user = null;
    notifyListeners();
  }
}