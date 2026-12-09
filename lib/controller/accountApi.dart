import 'dart:async';
import 'dart:convert';

import 'package:eventhub/constants/api_constants.dart';
import 'package:http/http.dart' as http;

class AccountApi {
  AccountApi({this.client});

  final http.Client? client;

  Future<String?> register(
    String name,
    String email,
    String password,
    String role,
  ) => _post(ApiConstants.registerApi, {
    'fullName': name,
    'email': email,
    'password': password,
    'role': role,
  });

  Future<String?> forgotPassword(String email) =>
      _post(ApiConstants.forgetPasswordApi, {'email': email});

  Future<String?> resetPassword(String token, String password) => _post(
    ApiConstants.resetPasswordApi,
    {'token': token, 'password': password},
  );

  Future<String?> _post(String url, Map<String, String> body) async {
    final activeClient = client ?? http.Client();
    try {
      final response = await activeClient
          .post(
            Uri.parse(url),
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'ngrok-skip-browser-warning': 'true',
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 20));
      if (response.statusCode == 204) return null;
      final result = jsonDecode(response.body);
      if (result is Map) {
        if (response.statusCode >= 200 &&
            response.statusCode < 300 &&
            result['success'] == true) {
          return null;
        }
        final error = result['error'];
        if (error is Map) {
          final details = error['details'];
          if (details is List) {
            for (final detail in details.whereType<Map>()) {
              final field = detail['path'];
              final message = detail['message'];
              if (message is String) {
                return '${field == 'fullName' ? 'Name' : field ?? 'Check your details'}: $message';
              }
            }
          }
          if (error['message'] is String) return error['message'] as String;
        }
      }
      return 'The request failed (${response.statusCode}). Try again.';
    } on TimeoutException {
      return 'The server took too long to respond. Try again.';
    } on FormatException {
      return 'The server returned an unexpected response. Try again.';
    } catch (_) {
      return 'Could not reach EventHub. Check your connection and try again.';
    } finally {
      if (client == null) activeClient.close();
    }
  }
}
