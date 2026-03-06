import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../api_service.dart';

class AuthProvider extends ChangeNotifier {
  Map<String, dynamic>? _user;
  String? _token;
  bool _loading = true;

  Map<String, dynamic>? get user => _user;
  String? get token => _token;
  bool get loading => _loading;
  bool get isAuthenticated => _token != null && _user != null;
  bool get isAdmin => _user?['role'] == 'admin';
  bool get isTeacher => _user?['role'] == 'teacher';
  bool get isStudent => _user?['role'] == 'student';

  final _api = ApiService();

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');
    if (_token != null) {
      _api.setToken(_token);
      try {
        _user = await _api.getUser();
      } catch (_) {
        _token = null;
        _api.setToken(null);
        await prefs.remove('token');
      }
    }
    _loading = false;
    notifyListeners();
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final res = await _api.login(email, password);
      if (res['success'] == true) {
        final data = res['data'] as Map<String, dynamic>? ?? res;
        _token = data['token'] as String?;
        _user = data['user'] as Map<String, dynamic>?;
        _api.setToken(_token);
        if (_token != null) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('token', _token!);
        }
        notifyListeners();
      }
      return res;
    } catch (e) {
      return {
        'success': false,
        'message': 'Login failed. Please check your credentials.',
      };
    }
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
    required String role,
    String? studentId,
    String? department,
    String? phone,
  }) async {
    try {
      final data = <String, dynamic>{
        'name': name,
        'email': email,
        'password': password,
        'role': role,
      };
      if (studentId != null) data['student_id'] = studentId;
      if (department != null) data['department'] = department;
      if (phone != null) data['phone'] = phone;

      final res = await _api.register(data);
      if (res['success'] == true) {
        return await login(email, password);
      }
      return res;
    } catch (e) {
      return {
        'success': false,
        'message': 'Registration failed. Please try again.',
      };
    }
  }

  Future<void> logout() async {
    try {
      await _api.logout();
    } catch (_) {}
    _user = null;
    _token = null;
    _api.setToken(null);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    notifyListeners();
  }

  Future<void> refreshUser() async {
    if (_token != null) {
      try {
        _user = await _api.getUser();
        notifyListeners();
      } catch (_) {}
    }
  }
}
