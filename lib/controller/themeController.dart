
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ThemeController extends GetxController {
  ThemeMode selectedTheme = ThemeMode.dark;

  void changeTheme(ThemeMode theme) {
    selectedTheme = theme;
    Get.changeThemeMode(theme);
  }
}
