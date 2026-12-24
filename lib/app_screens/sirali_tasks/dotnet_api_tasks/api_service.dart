import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiUser {
  final int id;
  final String username;
  final String fullName;
  final String role;

  ApiUser({
    required this.id,
    required this.username,
    required this.fullName,
    required this.role,
  });

  factory ApiUser.fromJson(Map<String, dynamic> json) {
    return ApiUser(
      id: json['Id'] ?? json['id'] ?? 0,
      username: json['Username'] ?? json['username'] ?? '',
      fullName: json['FullName'] ?? json['fullName'] ?? '',
      role: json['Role'] ?? json['role'] ?? 'User',
    );
  }
}

class ApiNote {
  final int id;
  final int userId;
  final String title;
  final String description;
  final String createdAt;

  ApiNote({
    required this.id,
    required this.userId,
    required this.title,
    required this.description,
    required this.createdAt,
  });

  factory ApiNote.fromJson(Map<String, dynamic> json) {
    return ApiNote(
      id: json['Id'] ?? json['id'] ?? 0,
      userId: json['UserId'] ?? json['userId'],
      title: json['Title'] ?? json['title'] ?? '',
      description: json['Description'] ?? json['description'] ?? '',
      createdAt: (json['CreatedAt'] ?? json['createdAt'] ?? '').toString(),
    );
  }
}

class ApiService {
  // Phone and API on LAN (192.168.1.95). HTTP port 50340 avoids self-signed HTTPS cert errors on physical devices.
  static const String baseUrl = 'http://10.102.167.145:50340/api'; 

  static const Map<String, String> _headers = {
    'Content-Type': 'application/json',
  };
  static const Duration _timeout = Duration(seconds: 10);

  static Future<http.Response> _withTimeout(
    Future<http.Response> request,
  ) async {
    try {
      return await request.timeout(_timeout);
    } on TimeoutException {
      throw Exception(
        'Connection timed out ($baseUrl). Check Windows Firewall for port 50340 and that phone & PC are on the same Wi-Fi.',
      );
    }
  }

  static String _extractError(http.Response response, String fallback) {
    try {
      final data = jsonDecode(response.body);
      if (data is Map<String, dynamic>) {
        if (data['message'] != null) return data['message'].toString();
        if (data['Message'] != null) return data['Message'].toString();
        if (data['ModelState'] is Map<String, dynamic>) {
          final errors = (data['ModelState'] as Map<String, dynamic>)
              .values
              .whereType<List>()
              .expand((e) => e)
              .map((e) => e.toString())
              .toList();
          if (errors.isNotEmpty) return errors.join('\n');
        }
      }
    } catch (_) {}
    return '$fallback (${response.statusCode})';
  }

  static Future<ApiUser> login({
    required String username,
    required String password,
  }) async {
    final response = await _withTimeout(
      http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: _headers,
        body: jsonEncode({
          'Username': username.trim(),
          'Password': password,
        }),
      ),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final userJson = (data['User'] ?? data['user']) as Map<String, dynamic>;
      return ApiUser.fromJson(userJson);
    }

    throw Exception(_extractError(response, 'Login failed'));
  }

  static Future<ApiUser> signup({
    required String username,
    required String fullName,
    required String password,
  }) async {
    final response = await _withTimeout(
      http.post(
        Uri.parse('$baseUrl/auth/signup'),
        headers: _headers,
        body: jsonEncode({
          'Username': username.trim(),
          'FullName': fullName.trim(),
          'Password': password,
        }),
      ),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final userJson = (data['User'] ?? data['user']) as Map<String, dynamic>;
      return ApiUser.fromJson(userJson);
    }

    throw Exception(_extractError(response, 'Signup failed'));
  }

  static Future<List<ApiNote>> getNotes({int? userId}) async {
    final uri = userId != null
        ? Uri.parse('$baseUrl/notes?userId=$userId')
        : Uri.parse('$baseUrl/notes');

    final response = await _withTimeout(http.get(uri, headers: _headers));
    if (response.statusCode >= 200 && response.statusCode < 300) {
      final list = jsonDecode(response.body) as List<dynamic>;
      return list
          .map((item) => ApiNote.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    throw Exception(_extractError(response, 'Failed to load notes'));
  }

  static Future<ApiNote> createNote({
    required String title,
    required String description,
    required int userId,
  }) async {
    final response = await _withTimeout(
      http.post(
        Uri.parse('$baseUrl/notes'),
        headers: _headers,
        body: jsonEncode({
          'UserId': userId,
          'Title': title.trim(),
          'Description': description.trim(),
        }),
      ),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return ApiNote.fromJson(data);
    }

    throw Exception(_extractError(response, 'Failed to save note'));
  }

  static Future<ApiNote> updateNote({
    required int id,
    required String title,
    required String description,
  }) async {
    final response = await _withTimeout(
      http.put(
        Uri.parse('$baseUrl/notes/$id'),
        headers: _headers,
        body: jsonEncode({
          'Title': title.trim(),
          'Description': description.trim(),
        }),
      ),
    );

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return ApiNote.fromJson(data);
    }

    throw Exception(_extractError(response, 'Failed to update note'));
  }

  static Future<void> deleteNote(int id) async {
    final response = await _withTimeout(
      http.delete(
        Uri.parse('$baseUrl/notes/$id'),
        headers: _headers,
      ),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(_extractError(response, 'Failed to delete note'));
    }
  }
}
