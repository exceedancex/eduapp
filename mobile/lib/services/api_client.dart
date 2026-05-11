import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/app_config.dart';
import '../models/app_models.dart';

class ApiClient {
  ApiClient({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      baseUrl = baseUrl ?? AppConfig.baseUrl;

  final http.Client _client;
  final String baseUrl;

  Future<AppUser> login({required String email, required String password}) {
    return _wrapRequest(() async {
      final response = await _client.post(
        _uri('/api/auth/login'),
        headers: _jsonHeaders,
        body: jsonEncode(<String, dynamic>{
          'email': email,
          'password': password,
        }),
      );
      return _parseResponse(response, (json) => AppUser.fromJson(_asMap(json)));
    });
  }

  Future<StudentDashboard> getStudentDashboard(int studentId) {
    return _wrapRequest(() async {
      final response = await _client.get(
        _uri('/api/students/$studentId/dashboard'),
        headers: _jsonHeaders,
      );
      return _parseResponse(
        response,
        (json) => StudentDashboard.fromJson(_asMap(json)),
      );
    });
  }

  Future<List<TeacherAssignmentSummary>> getTeacherAssignments(int teacherId) {
    return _wrapRequest(() async {
      final response = await _client.get(
        _uri('/api/teachers/$teacherId/assignments'),
        headers: _jsonHeaders,
      );
      return _parseResponse(
        response,
        (json) => (json as List<dynamic>? ?? const [])
            .map(
              (item) => TeacherAssignmentSummary.fromJson(
                Map<String, dynamic>.from(item as Map),
              ),
            )
            .toList(),
      );
    });
  }

  Future<TeacherAssignmentDetail> getTeacherAssignmentDetail({
    required int teacherId,
    required int classSubjectId,
  }) {
    return _wrapRequest(() async {
      final response = await _client.get(
        _uri('/api/teachers/$teacherId/assignments/$classSubjectId'),
        headers: _jsonHeaders,
      );
      return _parseResponse(
        response,
        (json) => TeacherAssignmentDetail.fromJson(_asMap(json)),
      );
    });
  }

  Future<TeacherAssignmentDetail> createGrade({
    required int actorUserId,
    required int studentId,
    required int classSubjectId,
    required int value,
    required String title,
    String? comment,
  }) {
    return _wrapRequest(() async {
      final response = await _client.post(
        _uri('/api/teachers/grades'),
        headers: _jsonHeaders,
        body: jsonEncode(<String, dynamic>{
          'actorUserId': actorUserId,
          'studentId': studentId,
          'classSubjectId': classSubjectId,
          'value': value,
          'title': title,
          'comment': comment,
        }),
      );
      return _parseResponse(
        response,
        (json) => TeacherAssignmentDetail.fromJson(_asMap(json)),
      );
    });
  }

  Future<TeacherAssignmentDetail> upsertFinalGrade({
    required int actorUserId,
    required int studentId,
    required int classSubjectId,
    required int value,
    String? comment,
  }) {
    return _wrapRequest(() async {
      final response = await _client.put(
        _uri('/api/teachers/final-grades'),
        headers: _jsonHeaders,
        body: jsonEncode(<String, dynamic>{
          'actorUserId': actorUserId,
          'studentId': studentId,
          'classSubjectId': classSubjectId,
          'value': value,
          'comment': comment,
        }),
      );
      return _parseResponse(
        response,
        (json) => TeacherAssignmentDetail.fromJson(_asMap(json)),
      );
    });
  }

  Future<AdminDashboard> getAdminDashboard(int adminId) {
    return _wrapRequest(() async {
      final response = await _client.get(
        _uri('/api/admin/dashboard', <String, String>{'adminId': '$adminId'}),
        headers: _jsonHeaders,
      );
      return _parseResponse(
        response,
        (json) => AdminDashboard.fromJson(_asMap(json)),
      );
    });
  }

  Future<AppUser> createManagedUser({
    required int actorUserId,
    required String name,
    required String email,
    required String password,
    required UserRole role,
    int? schoolClassId,
    bool enabled = true,
  }) {
    return _createUser(
      path: '/api/admin/users',
      actorUserId: actorUserId,
      name: name,
      email: email,
      password: password,
      role: role,
      schoolClassId: schoolClassId,
      enabled: enabled,
    );
  }

  Future<SchoolClassItem> createSchoolClass({
    required int actorUserId,
    required int startYear,
    required String classCode,
  }) {
    return _wrapRequest(() async {
      final response = await _client.post(
        _uri('/api/admin/classes'),
        headers: _jsonHeaders,
        body: jsonEncode(<String, dynamic>{
          'actorUserId': actorUserId,
          'startYear': startYear,
          'classCode': classCode,
        }),
      );
      return _parseResponse(
        response,
        (json) => SchoolClassItem.fromJson(_asMap(json)),
      );
    });
  }

  Future<SubjectItem> createSubject({
    required int actorUserId,
    required String name,
    required String description,
    required String requiredBook,
    required String lessonsDescription,
  }) {
    return _wrapRequest(() async {
      final response = await _client.post(
        _uri('/api/admin/subjects'),
        headers: _jsonHeaders,
        body: jsonEncode(<String, dynamic>{
          'actorUserId': actorUserId,
          'name': name,
          'description': description,
          'requiredBook': requiredBook,
          'lessonsDescription': lessonsDescription,
        }),
      );
      return _parseResponse(
        response,
        (json) => SubjectItem.fromJson(_asMap(json)),
      );
    });
  }

  Future<ClassSubjectItem> createClassSubject({
    required int actorUserId,
    required int schoolClassId,
    required int subjectId,
    required int teacherId,
    required String schoolYear,
  }) {
    return _wrapRequest(() async {
      final response = await _client.post(
        _uri('/api/admin/class-subjects'),
        headers: _jsonHeaders,
        body: jsonEncode(<String, dynamic>{
          'actorUserId': actorUserId,
          'schoolClassId': schoolClassId,
          'subjectId': subjectId,
          'teacherId': teacherId,
          'schoolYear': schoolYear,
        }),
      );
      return _parseResponse(
        response,
        (json) => ClassSubjectItem.fromJson(_asMap(json)),
      );
    });
  }

  Future<SuperAdminDashboard> getSuperAdminDashboard(int actorUserId) {
    return _wrapRequest(() async {
      final response = await _client.get(
        _uri(
          '/api/super-admin/dashboard',
          <String, String>{'actorId': '$actorUserId'},
        ),
        headers: _jsonHeaders,
      );
      return _parseResponse(
        response,
        (json) => SuperAdminDashboard.fromJson(_asMap(json)),
      );
    });
  }

  Future<AppUser> createPrivilegedUser({
    required int actorUserId,
    required String name,
    required String email,
    required String password,
    required UserRole role,
    bool enabled = true,
  }) {
    return _createUser(
      path: '/api/super-admin/users',
      actorUserId: actorUserId,
      name: name,
      email: email,
      password: password,
      role: role,
      enabled: enabled,
    );
  }

  void close() {
    _client.close();
  }

  Uri _uri(String path, [Map<String, String>? queryParameters]) {
    final base = Uri.parse('$baseUrl$path');
    return queryParameters == null
        ? base
        : base.replace(queryParameters: queryParameters);
  }

  Future<AppUser> _createUser({
    required String path,
    required int actorUserId,
    required String name,
    required String email,
    required String password,
    required UserRole role,
    int? schoolClassId,
    bool enabled = true,
  }) {
    return _wrapRequest(() async {
      final response = await _client.post(
        _uri(path),
        headers: _jsonHeaders,
        body: jsonEncode(<String, dynamic>{
          'actorUserId': actorUserId,
          'name': name,
          'email': email,
          'password': password,
          'role': role.apiValue,
          'enabled': enabled,
          'schoolClassId': schoolClassId,
        }),
      );
      return _parseResponse(response, (json) => AppUser.fromJson(_asMap(json)));
    });
  }

  Future<T> _wrapRequest<T>(Future<T> Function() callback) async {
    try {
      return await callback();
    } on ApiException {
      rethrow;
    } on http.ClientException catch (exception) {
      throw ApiException(
        'Could not reach the backend at $baseUrl. ${exception.message}',
      );
    } on FormatException {
      throw ApiException('The backend returned an unexpected response format.');
    } catch (exception) {
      throw ApiException('Request failed: $exception');
    }
  }

  T _parseResponse<T>(http.Response response, T Function(Object? json) parser) {
    final decoded = _decodeBody(response.body);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return parser(decoded);
    }

    final message =
        _extractErrorMessage(decoded) ??
        'Request failed with status ${response.statusCode}.';
    throw ApiException(message, response.statusCode);
  }

  Object? _decodeBody(String body) {
    if (body.trim().isEmpty) {
      return null;
    }
    return jsonDecode(body);
  }

  Map<String, dynamic> _asMap(Object? value) {
    return Map<String, dynamic>.from(value as Map);
  }

  String? _extractErrorMessage(Object? decoded) {
    if (decoded is Map && decoded['message'] is String) {
      return decoded['message'] as String;
    }
    if (decoded is String && decoded.isNotEmpty) {
      return decoded;
    }
    return null;
  }

  static const Map<String, String> _jsonHeaders = <String, String>{
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };
}

class ApiException implements Exception {
  const ApiException(this.message, [this.statusCode]);

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}
