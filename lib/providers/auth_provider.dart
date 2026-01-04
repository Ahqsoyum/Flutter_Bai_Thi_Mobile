import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../user/auth_service.dart';
import '../models/user.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  User? _user; 
  bool _isLoggedIn = false;

  User? get user => _user;
  bool get isLoggedIn => _isLoggedIn;

  Future<bool> login(String account, String password) async {
    final result = await _authService.login(account, password);
    if (result != null) {
      _user = User.fromFirestore(result['id'], result);
      _isLoggedIn = true;
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<String?> registerUser({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    return await _authService.register(
      name: name,
      email: email,
      phone: phone,
      password: password,
    );
  }

  Future<String?> updateUserProfile({
    required String name,
    required String phone,
    required String email,
    String? oldPassword,
    String? newPassword,
  }) async {
    try {
      if (_user == null) return "Phiên đăng nhập hết hạn";

      if (newPassword != null && newPassword.isNotEmpty) {
        if (oldPassword != _user!.password) return "Mật khẩu cũ không đúng";
        if (newPassword == oldPassword) return "Mật khẩu mới không được trùng cũ";
      }

      Map<String, dynamic> updateData = {'name': name, 'phone': phone, 'mail': email};
      if (newPassword != null && newPassword.isNotEmpty) updateData['password'] = newPassword;

      await _firestore.collection('users').doc(_user!.id).update(updateData);

      _user = User(
        id: _user!.id,
        name: name,
        email: email,
        phone: phone,
        password: (newPassword != null && newPassword.isNotEmpty) ? newPassword : _user!.password,
      );

      notifyListeners();
      return null; 
    } catch (e) {
      return "Lỗi: $e";
    }
  }

  void logout() {
    _user = null;
    _isLoggedIn = false;
    notifyListeners(); 
  }
}