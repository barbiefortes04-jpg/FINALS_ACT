import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class ApiService {
  static final ApiService _instance = ApiService._();
  static ApiService get instance => _instance;
  factory ApiService() => _instance;

  late final Dio _dio;
  String? _token;

  ApiService._() {
    final baseUrl = kIsWeb
        ? 'http://localhost:8000/api'
        : 'http://10.0.2.2:8000/api';
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {'Content-Type': 'application/json'},
      ),
    );
  }

  void setToken(String? token) {
    _token = token;
    if (token != null) {
      _dio.options.headers['Authorization'] = 'Bearer $token';
    } else {
      _dio.options.headers.remove('Authorization');
    }
  }

  // Auth
  Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await _dio.post(
      '/login',
      data: {'email': email, 'password': password},
    );
    return Map<String, dynamic>.from(res.data);
  }

  Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    final res = await _dio.post('/register', data: data);
    return Map<String, dynamic>.from(res.data);
  }

  Future<void> logout() async {
    await _dio.post('/logout');
  }

  Future<Map<String, dynamic>> getUser() async {
    final res = await _dio.get('/user');
    return Map<String, dynamic>.from(res.data['data'] ?? res.data);
  }

  // Profile
  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    final res = await _dio.put('/profile', data: data);
    return Map<String, dynamic>.from(res.data);
  }

  Future<Map<String, dynamic>> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    final res = await _dio.post(
      '/change-password',
      data: {'current_password': currentPassword, 'new_password': newPassword},
    );
    return Map<String, dynamic>.from(res.data);
  }

  // Projects
  Future<List<dynamic>> getProjects({String? status}) async {
    final params = <String, dynamic>{};
    if (status != null && status.isNotEmpty) params['status'] = status;
    final res = await _dio.get('/projects', queryParameters: params);
    final data = res.data['data'];
    if (data is Map && data.containsKey('data'))
      return List<dynamic>.from(data['data']);
    return List<dynamic>.from(data ?? []);
  }

  Future<Map<String, dynamic>> getProject(String id) async {
    final res = await _dio.get('/projects/$id');
    return Map<String, dynamic>.from(res.data['data'] ?? res.data);
  }

  Future<Map<String, dynamic>> createProject(Map<String, dynamic> data) async {
    final res = await _dio.post('/projects', data: data);
    return Map<String, dynamic>.from(res.data);
  }

  Future<Map<String, dynamic>> updateProjectStatus(
    String id,
    String status, {
    String? notes,
    double? grade,
  }) async {
    final data = <String, dynamic>{'status': status};
    if (notes != null) data['notes'] = notes;
    if (grade != null) data['grade'] = grade;
    final res = await _dio.post('/projects/$id/status', data: data);
    return Map<String, dynamic>.from(res.data);
  }

  Future<Map<String, dynamic>> addSubmission(
    String projectId,
    Map<String, dynamic> data,
  ) async {
    final res = await _dio.post('/projects/$projectId/submissions', data: data);
    return Map<String, dynamic>.from(res.data);
  }

  Future<Map<String, dynamic>> addComment(
    String projectId,
    String content, {
    String type = 'general',
  }) async {
    final res = await _dio.post(
      '/projects/$projectId/comments',
      data: {'content': content, 'comment_type': type},
    );
    return Map<String, dynamic>.from(res.data);
  }

  // Admin
  Future<List<dynamic>> getUsers() async {
    final res = await _dio.get('/users');
    return List<dynamic>.from(res.data['data'] ?? []);
  }

  Future<Map<String, dynamic>> createUser(Map<String, dynamic> data) async {
    final res = await _dio.post('/users', data: data);
    return Map<String, dynamic>.from(res.data);
  }

  Future<Map<String, dynamic>> updateUser(
    String id,
    Map<String, dynamic> data,
  ) async {
    final res = await _dio.put('/users/$id', data: data);
    return Map<String, dynamic>.from(res.data);
  }

  Future<Map<String, dynamic>> deleteUser(String id) async {
    final res = await _dio.delete('/users/$id');
    return Map<String, dynamic>.from(res.data);
  }

  Future<Map<String, dynamic>> assignTeacher(
    String projectId,
    String teacherId,
  ) async {
    final res = await _dio.post(
      '/projects/$projectId/assign-teacher',
      data: {'teacher_id': teacherId},
    );
    return Map<String, dynamic>.from(res.data);
  }

  Future<List<dynamic>> getAuditLogs({
    String? action,
    String? resourceType,
    int limit = 100,
  }) async {
    final params = <String, dynamic>{'limit': limit};
    if (action != null && action.isNotEmpty) params['action'] = action;
    if (resourceType != null && resourceType.isNotEmpty)
      params['resource_type'] = resourceType;
    final res = await _dio.get('/admin/audit-logs', queryParameters: params);
    return List<dynamic>.from(res.data['data'] ?? []);
  }

  Future<List<dynamic>> getContactMessages({
    String? status,
    String? priority,
  }) async {
    final params = <String, dynamic>{};
    if (status != null && status.isNotEmpty) params['status'] = status;
    if (priority != null && priority.isNotEmpty) params['priority'] = priority;
    final res = await _dio.get(
      '/admin/contact-messages',
      queryParameters: params,
    );
    return List<dynamic>.from(res.data['data'] ?? []);
  }

  Future<Map<String, dynamic>> updateContactMessage(
    String id,
    Map<String, dynamic> data,
  ) async {
    final res = await _dio.put('/admin/contact-messages/$id', data: data);
    return Map<String, dynamic>.from(res.data);
  }

  Future<Map<String, dynamic>> submitContact(Map<String, dynamic> data) async {
    final res = await _dio.post('/contact', data: data);
    return Map<String, dynamic>.from(res.data);
  }

  // Exports
  Future<List<dynamic>> exportStudentProgress() async {
    final res = await _dio.get('/admin/export/student-progress');
    return List<dynamic>.from(res.data['data'] ?? []);
  }

  Future<List<dynamic>> exportCompletedProjects() async {
    final res = await _dio.get('/admin/export/completed-projects');
    return List<dynamic>.from(res.data['data'] ?? []);
  }

  Future<List<dynamic>> exportMentorSummary() async {
    final res = await _dio.get('/admin/export/mentor-summary');
    return List<dynamic>.from(res.data['data'] ?? []);
  }

  Future<List<dynamic>> getSuccessPapers() async {
    final res = await _dio.get('/success-papers');
    return List<dynamic>.from(res.data['data'] ?? []);
  }
}
