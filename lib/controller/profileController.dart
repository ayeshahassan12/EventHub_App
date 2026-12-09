import 'dart:async';
import 'dart:convert';

import 'package:eventhub/constants/api_constants.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ProfileController extends GetxController {
  String fullName = '';
  String email = '';
  String phone = '';

  bool isLoading = true;
  bool isSaving = false;

  String loadError = '';
  String saveError = '';

  static const String _loginMessage = 'Please log in again.';

  @override
  void onInit() {
    super.onInit();
    getProfile();
  }

  Future<Map<String, String>?> _getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    if (token == null || token.isEmpty) {
      Get.snackbar('Login required', _loginMessage);
      return null;
    }

    return {
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
      'ngrok-skip-browser-warning': 'true',
    };
  }

 
  String? _readProfile(http.Response response) {
    if (response.statusCode == 401) {
      return 'Session expired. Please log in again.';
    }

    final dynamic result;
    try {
      result = jsonDecode(response.body);
    } catch (_) {
      return 'Server sent an invalid response (${response.statusCode}).';
    }

    if (result is! Map<String, dynamic>) {
      return 'Unexpected response from server.';
    }

    if (response.statusCode != 200 || result['success'] != true) {
      final error = result['error'];
      final message = error is Map ? error['message'] : error;

      if (message is String && message.trim().isNotEmpty) {
        return message;
      }

      return 'Request failed (${response.statusCode}).';
    }

    final data = result['data'];

    if (data is! Map ||
        data['fullName'] is! String ||
        data['email'] is! String) {
      return 'Profile details missing from response.';
    }

    fullName = data['fullName'] as String;
    email = data['email'] as String;
    phone = data['phone']?.toString() ?? '';

    return null;
  }

  String _errorMessage(Object error) {
    if (error is TimeoutException) {
      return 'Request timed out. Please try again.';
    }

    if (error is http.ClientException) {
      return 'Could not connect. Check your backend and ngrok connection.';
    }

    return 'Something went wrong. Please try again.';
  }

  Future<void> getProfile() async {
    isLoading = true;
    loadError = '';
    update();

    try {
      final headers = await _getHeaders();

      if (headers == null) {
        loadError = _loginMessage;
        return;
      }

      final response = await http
          .get(
            Uri.parse(ApiConstants.checkSignedInProfile),
            headers: headers,
          )
          .timeout(const Duration(seconds: 15));

      loadError = _readProfile(response) ?? '';
    } catch (error) {
      loadError = _errorMessage(error);
    } finally {
      isLoading = false;

      if (!isClosed) {
        update();
      }
    }
  }

  Future<bool> saveProfile({
    required String newName,
    required String newPhone,
  }) async {
    if (isSaving) return false;

    saveError = '';

    final nameValue = newName.trim();
    final phoneValue = newPhone.trim();

    if (nameValue.isEmpty) {
      saveError = 'Please enter your full name.';
      update();
      return false;
    }

    final changes = <String, dynamic>{};

    if (nameValue != fullName) {
      changes['fullName'] = nameValue;
    }

    if (phoneValue != phone) {
      if (phoneValue.isNotEmpty &&
          !RegExp(r'^\+92[0-9]{10}$').hasMatch(phoneValue)) {
        saveError = 'Enter 10 digits.';
        update();
        return false;
      }

      changes['phone'] = phoneValue;
    }

    if (changes.isEmpty) return true;

    isSaving = true;
    update();

    try {
      final headers = await _getHeaders();

      if (headers == null) {
        saveError = _loginMessage;
        return false;
      }

      headers['Content-Type'] = 'application/json';

      final response = await http
          .patch(
            Uri.parse(ApiConstants.updateProfileFields),
            headers: headers,
            body: jsonEncode(changes),
          )
          .timeout(const Duration(seconds: 15));

      saveError = _readProfile(response) ?? '';
      return saveError.isEmpty;
    } catch (error) {
      saveError = _errorMessage(error);
      return false;
    } finally {
      isSaving = false;

      if (!isClosed) {
        update();
      }
    }
  }
}