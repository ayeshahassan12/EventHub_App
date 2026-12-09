import 'dart:convert';
import 'package:eventhub/constants/api_constants.dart';
import 'package:eventhub/controller/accountApi.dart';
import 'package:eventhub/views/bottomNavigationBar.dart';
import 'package:eventhub/views/organizersEventScreen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthController extends GetxController {
  final loginEmailController = TextEditingController();
  final loginPasswordController = TextEditingController();

  final isLoginPasswordHidden = true.obs;
  final isSignupPasswordHidden = true.obs;
  final isConfirmPasswordHidden = true.obs;
  final isLoading = false.obs;

  void toggleLoginPassword() => isLoginPasswordHidden.toggle();
  void toggleSignupPassword() => isSignupPasswordHidden.toggle();
  void toggleConfirmPassword() => isConfirmPasswordHidden.toggle();

  final headers = {
    'Content-Type': 'application/json',
    'ngrok-skip-browser-warning': 'true',
  };

  Future<void> login() async {
    if (isLoading.value) return;
    final email = loginEmailController.text.trim();
    final password = loginPasswordController.text;
    if (email.isEmpty || password.isEmpty) {
      Get.snackbar('Error', 'Please enter email and password.');
      return;
    }
    isLoading.value = true;
    try {
      final response = await http.post(Uri.parse(ApiConstants.loginApi),
        headers: headers, body: jsonEncode({'email': email, 'password': password}),
      ).timeout(const Duration(seconds: 15));
      final result = jsonDecode(response.body);
      if (response.statusCode != 200 || result['success'] != true) {
        Get.snackbar('Login failed', result['error']?['message'] ?? 'Please try again.');
        return;
      }
      final token = result['data']['accessToken'];
      final role = result['data']['user']['role'];
      if (token is! String || token.isEmpty || (role != 'USER' && role != 'ORGANIZER')) {
        Get.snackbar('Login failed', 'Account details are incomplete.');
        return;
      }
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', token);
      if (role == 'ORGANIZER') {
        Get.offAll(() => const Organizerseventscreen());
      } else {
        Get.offAll(() => Bottomnavigationbar());
      }
    } catch (_) {
      Get.snackbar('Login error', 'Could not sign in. Check the connection and retry.');
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> signup({
    required String name,
    required String email,
    required String password,
    required String confirm,
    required String role,
  }) async {
    if (isLoading.value) return false;
    name = name.trim();
    email = email.trim();
    if (name.isEmpty || email.isEmpty || password.isEmpty || confirm.isEmpty) {
      Get.snackbar('Error', 'Please fill all fields.');
      return false;
    }
    if (!GetUtils.isEmail(email)) {
      Get.snackbar('Error', 'Please enter a valid email.');
      return false;
    }
    if (password != confirm) {
      Get.snackbar('Error', 'Passwords do not match.');
      return false;
    }
    if (password.length < 10) {
      Get.snackbar('Signup', 'Use at least 10 characters for your password.');
      return false;
    }
    isLoading.value = true;
    try {
      final error = await AccountApi().register(name, email, password, role);
      if (error != null) {
        Get.snackbar('Signup failed', error);
        return false;
      }
      return true;
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    loginEmailController.dispose();
    loginPasswordController.dispose();
    super.onClose();
  }
}
