import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class BackendUser {
  const BackendUser({
    required this.id,
    required this.email,
    required this.fullName,
    required this.aliasName,
    this.avatarUrl,
  });

  final int id;
  final String email;
  final String fullName;
  final String aliasName;
  final String? avatarUrl;

  factory BackendUser.fromJson(Map<String, dynamic> json) {
    final idValue = json['id'];
    if (idValue is! int) {
      throw const FormatException('ข้อมูล id จาก Backend ไม่ถูกต้อง');
    }

    return BackendUser(
      id: idValue,
      email: (json['email'] as String?) ?? '',
      fullName: (json['full_name'] as String?) ?? '',
      aliasName: (json['alias_name'] as String?) ?? '',
      avatarUrl: json['avatar_url'] as String?,
    );
  }
}

class AuthService {
  const AuthService();

  static const String _envApiBaseUrl = String.fromEnvironment('API_BASE_URL');

  // URL ของ Go Backend (SERVER_PORT=8888)
  // สามารถ override ได้ด้วย --dart-define=API_BASE_URL=http://<MAC_IP>:8888
  static String get apiBaseUrl {
    if (_envApiBaseUrl.isNotEmpty) {
      return _envApiBaseUrl;
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      // Android Emulator ใช้ 10.0.2.2 เพื่อเชื่อมต่อไปยัง localhost ของเครื่อง Mac
      return 'https://tripneedii-api-backend-api.csmsu.net/';
    }
    return 'https://tripneedii-api-backend-api.csmsu.net/';
  }

  Future<BackendUser> loginWithGoogleIdToken(String idToken) async {
    if (idToken.isEmpty) {
      throw const FormatException('ไม่ได้รับ Google ID Token');
    }

    final response = await http
        .post(
          Uri.parse('$apiBaseUrl/auth/google'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'id_token': idToken}),
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      String message = 'Backend Error (${response.statusCode})';
      try {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic> && decoded['error'] is String) {
          message = decoded['error'] as String;
        } else if (response.body.isNotEmpty) {
          message = '$message: ${response.body}';
        }
      } catch (_) {
        if (response.body.isNotEmpty) {
          message = '$message: ${response.body}';
        }
      }
      throw Exception(message);
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('รูปแบบคำตอบจาก Backend ไม่ถูกต้อง');
    }

    return BackendUser.fromJson(decoded);
  }
}
