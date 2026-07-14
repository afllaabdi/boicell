import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/controllers/theme_controller.dart';

class SettingsView extends StatelessWidget {
  SettingsView({super.key});

  final ThemeController themeController = Get.find<ThemeController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Pengaturan Aplikasi',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF005478),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: ListView(
        children: [
          const SizedBox(height: 8),

          /// DARK MODE TOGGLE
          Obx(
            () => SwitchListTile(
              title: const Text(
                'Mode Gelap',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
              subtitle: const Text(
                'Aktifkan tema gelap untuk kenyamanan mata',
              ),
              value: themeController.isDarkMode.value,
              onChanged: themeController.toggleTheme,
              secondary: const Icon(Icons.dark_mode),
            ),
          ),
        ],
      ),
    );
  }
}
