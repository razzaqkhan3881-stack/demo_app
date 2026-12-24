import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../attendance/data/attendance_store.dart';
import '../../attendance/models/attendance_models.dart';

class AttendanceApi implements AttendanceStore {
  AttendanceApi({required this.baseUrl, http.Client? client})
    : _client = client ?? http.Client();

  static const _configuredUrl = String.fromEnvironment('ASSIGNMENT_2_API_URL');

  static final instance = AttendanceApi(
    baseUrl: Uri.parse(
      _configuredUrl.isNotEmpty
          ? _configuredUrl
          : !kIsWeb && defaultTargetPlatform == TargetPlatform.android
          ? 'http://192.168.1.50:50340/api/assignment'
          : 'http://localhost:50340/api/assignment',
    ),
  );

  final Uri baseUrl;
  final http.Client _client;

  Future<http.Response> _request(
    String method,
    String route, {
    Map<String, String>? query,
    Map<String, Object>? body,
  }) async {
    final basePath = baseUrl.path.replaceFirst(RegExp(r'/$'), '');
    final uri = baseUrl.replace(
      path: '$basePath/$route',
      queryParameters: query,
    );
    final request = http.Request(method, uri);
    request.headers['Accept'] = 'application/json';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json; charset=UTF-8';
      request.body = jsonEncode(body);
    }

    final http.Response response;
    try {
      response = await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 12));
    } on TimeoutException {
      throw const AttendanceRequestException(
        'The Assignment 2 API timed out. Check that the server is running.',
      );
    } on http.ClientException {
      throw const AttendanceRequestException(
        'Could not connect to the Assignment 2 API. Check the server address.',
      );
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response;
    }
    if (response.statusCode == 409) throw const AttendanceConflict();
    if (response.statusCode == 400) {
      throw AttendanceRequestException(_validationMessage(response));
    }
    if (response.statusCode == 404) {
      throw const AttendanceRequestException(
        'The API endpoint or record was not found.',
      );
    }
    throw AttendanceRequestException(
      'The Assignment 2 API returned HTTP ${response.statusCode}.',
    );
  }

  String _validationMessage(http.Response response) {
    try {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (data is Map<String, dynamic>) {
        final modelState = data['ModelState'];
        if (modelState is Map<String, dynamic>) {
          for (final errors in modelState.values) {
            if (errors is List && errors.isNotEmpty && errors.first is String) {
              return errors.first as String;
            }
          }
        }
        final message = data['Message'];
        if (message is String && message.isNotEmpty) return message;
      }
    } on FormatException {
      return 'The API rejected the submitted values.';
    }
    return 'The API rejected the submitted values.';
  }

  Future<List<T>> _list<T>(
    String route,
    T Function(Map<String, dynamic> item) parse, {
    Map<String, String>? query,
  }) async {
    final response = await _request('GET', route, query: query);
    final rows = jsonDecode(utf8.decode(response.bodyBytes)) as List<dynamic>;
    return rows.map((row) => parse(row as Map<String, dynamic>)).toList();
  }

  Course _course(Map<String, dynamic> data) => Course(
    id: data['id'] as int,
    title: data['title'] as String,
    code: data['code'] as String?,
  );

  ClassGroup _classGroup(Map<String, dynamic> data) => ClassGroup(
    id: data['id'] as int,
    course: _course(data['course'] as Map<String, dynamic>),
    discipline: data['discipline'] as String,
    semester: data['semester'] as int,
    section: data['section'] as String,
  );

  @override
  Future<List<Course>> courses() => _list('courses', _course);

  @override
  Future<void> addCourse({required String title, required String code}) async {
    await _request('POST', 'courses', body: {'title': title, 'code': code});
  }

  @override
  Future<List<ClassGroup>> classes() => _list('classes', _classGroup);

  @override
  Future<void> addClass({
    required int courseId,
    required String discipline,
    required int semester,
    required String section,
  }) async {
    await _request(
      'POST',
      'classes',
      body: {
        'courseId': courseId,
        'discipline': discipline,
        'semester': semester,
        'section': section,
      },
    );
  }

  @override
  Future<List<ClassSchedule>> schedules({int? weekday}) => _list(
    'schedules',
    (data) => ClassSchedule(
      id: data['id'] as int,
      group: _classGroup(data['group'] as Map<String, dynamic>),
      weekday: data['weekday'] as int,
      timeSlot: data['timeSlot'] as int,
    ),
    query: weekday == null ? null : {'weekday': '$weekday'},
  );

  @override
  Future<void> saveSchedule({
    int? id,
    required int classId,
    required int weekday,
    required int timeSlot,
  }) async {
    await _request(
      id == null ? 'POST' : 'PUT',
      id == null ? 'schedules' : 'schedules/$id',
      body: {'classId': classId, 'weekday': weekday, 'timeSlot': timeSlot},
    );
  }

  @override
  Future<void> deleteSchedule(int id) async {
    await _request('DELETE', 'schedules/$id');
  }

  @override
  Future<List<AttendanceStudent>> students(int classId, DateTime date) => _list(
    'classes/$classId/students',
    (data) => AttendanceStudent(
      id: data['id'] as int,
      registrationNumber: data['registrationNumber'] as String,
      name: data['name'] as String,
      isPresent: data['isPresent'] as bool?,
    ),
    query: {'date': attendanceDateKey(date)},
  );

  @override
  Future<void> addStudent({
    required int classId,
    required String registrationNumber,
    required String name,
    required DateTime date,
  }) async {
    await _request(
      'POST',
      'classes/$classId/students',
      query: {'date': attendanceDateKey(date)},
      body: {'registrationNumber': registrationNumber, 'name': name},
    );
  }

  @override
  Future<void> markAttendance(
    int studentId,
    DateTime date,
    bool present,
  ) async {
    await _request(
      'PUT',
      'students/$studentId/attendance/${attendanceDateKey(date)}',
      body: {'isPresent': present},
    );
  }
}
