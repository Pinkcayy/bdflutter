import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  ApiService._();

  static const String _baseUrl =
      'https://proyectoventas-basedatos-backend.onrender.com/api';

  static Future<http.Response> _request(
      String path, {
        String method = 'GET',
        Map<String, String>? headers,
        Object? body,
        bool authRequired = true,
      }) async {
    final uri = Uri.parse('$_baseUrl$path');
    final defaultHeaders = <String, String>{
      'Content-Type': 'application/json',
    };

    if (authRequired) {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');
      if (token != null && token.isNotEmpty) {
        defaultHeaders['Authorization'] = 'Bearer $token';
      }
    }

    if (headers != null) {
      defaultHeaders.addAll(headers);
    }

    // ✅ DEBUG request
    print('➡️ [$method] $uri');
    print('➡️ Headers: $defaultHeaders');
    if (body != null) print('➡️ Body: $body');

    late http.Response response;

    switch (method) {
      case 'POST':
        response = await http.post(uri, headers: defaultHeaders, body: body);
        break;
      case 'PUT':
        response = await http.put(uri, headers: defaultHeaders, body: body);
        break;
      case 'DELETE':
        response = await http.delete(uri, headers: defaultHeaders);
        break;
      default:
        response = await http.get(uri, headers: defaultHeaders);
    }

    // ✅ DEBUG response
    print('⬅️ Status: ${response.statusCode}');
    print('⬅️ Response body: ${response.body}');

    return response;
  }

  static Future<dynamic> postJson(
      String path,
      Map<String, dynamic> data, {
        bool authRequired = true,
      }) async {
    final response = await _request(
      path,
      method: 'POST',
      body: jsonEncode(data),
      authRequired: authRequired,
    );
    return _parseJson(response);
  }

  static Future<dynamic> getJson(
      String path, {
        bool authRequired = true,
      }) async {
    final response = await _request(
      path,
      method: 'GET',
      authRequired: authRequired,
    );
    return _parseJson(response);
  }

  static Future<dynamic> putJson(
      String path,
      Map<String, dynamic> data, {
        bool authRequired = true,
      }) async {
    final response = await _request(
      path,
      method: 'PUT',
      body: jsonEncode(data),
      authRequired: authRequired,
    );
    return _parseJson(response);
  }

  static Future<void> delete(
      String path, {
        bool authRequired = true,
      }) async {
    final response = await _request(
      path,
      method: 'DELETE',
      authRequired: authRequired,
    );
    _ensureSuccess(response);
  }

  static dynamic _parseJson(http.Response response) {
    _ensureSuccess(response);
    if (response.body.isEmpty) return {};
    return jsonDecode(response.body);
  }

  static void _ensureSuccess(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        statusCode: response.statusCode,
        message: response.body.isNotEmpty
            ? response.body
            : 'Error sin cuerpo en la respuesta',
      );
    }
  }
}

class ApiException implements Exception {
  final int statusCode;
  final String message;

  ApiException({required this.statusCode, required this.message});

  @override
  String toString() => 'ApiException($statusCode): $message';
}
