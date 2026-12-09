import 'dart:async';
import 'dart:convert';

import 'package:eventhub/constants/api_constants.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class BookingApi {
  static final changes = 0.obs;
  static const base = ApiConstants.reservingTickets;

  static Future<dynamic> request(
    String url, {
    bool post = false,
    Map<String, dynamic>? body,
    String? key,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null || token.isEmpty) {
        Get.snackbar('Login required', 'Please log in to see your bookings.');
        return null;
      }

      final headers = {
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'ngrok-skip-browser-warning': 'true',
        if (body != null) 'Content-Type': 'application/json',
        if (key != null) 'Idempotency-Key': key,
      };

      final uri = Uri.parse(url);

      final call = post
          ? http.post(
              uri,
              headers: headers,
              body: body == null ? null : jsonEncode(body),
            )
          : http.get(uri, headers: headers);

      final response = await call.timeout(const Duration(seconds: 15));
      final result = jsonDecode(response.body);

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          result is Map &&
          result['success'] == true) {
        return result['data'];
      }

      final error = result is Map ? result['error'] : null;
      final message = error is Map && error['message'] is String
          ? error['message'] as String
          : 'Request failed (${response.statusCode}).';

      Get.snackbar('Booking request', message);
    } on TimeoutException {
      Get.snackbar('Request timed out', 'Please try again.');
    } catch (_) {
      Get.snackbar(
        'Booking request failed',
        'Check your connection and try again.',
      );
    }

    return null;
  }
}