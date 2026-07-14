import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController extends GetxController {
  static const _key = 'isDarkMode';

  final isDarkMode = false.obs;

  @override
  void onInit() {
    super.onInit();
    _loadTheme();
  }

  /// LOAD THEME DARI LOCAL
  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    isDarkMode.value = prefs.getBool(_key) ?? false;
    _applyTheme();
  }

  /// TOGGLE THEME
  Future<void> toggleTheme(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    isDarkMode.value = value;
    await prefs.setBool(_key, value);
    _applyTheme();
  }

  void _applyTheme() {
    Get.changeThemeMode(
      isDarkMode.value ? ThemeMode.dark : ThemeMode.light,
    );
  }
}
