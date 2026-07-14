import 'package:boicell/app/content/splash/admin_splash_view.dart';
import 'package:boicell/app/content/splash/controller/admin_splash_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'login_view.dart';
import 'package:boicell/app/auth/controllers/auth_controller.dart';
import 'package:boicell/app/customer/navigation/main_navigation_view.dart';
import 'package:boicell/app/admin/navigation/admin_navigation_view.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final splashController = Get.find<AdminSplashController>();
    final supabase = Supabase.instance.client;

    return StreamBuilder<AuthState>(
      stream: supabase.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session = snapshot.data?.session;

        /// BELUM LOGIN
        if (session == null) {
          return LoginView();
        }

        return Obx(() {
          if (auth.isLoadingRole.value) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          /// ==========================
          /// ADMIN FLOW (SPLASH SEKALI)
          /// ==========================
          if (auth.role.value == 'admin') {
            if (!splashController.hasShownSplash.value) {
              debugPrint('🚀 SHOW ADMIN SPLASH (ONCE)');
              return const AdminSplashView();
            }

            debugPrint('➡️ GO TO ADMIN NAV');
            return const AdminNavigationView();
          }

          /// ==========================
          /// CUSTOMER FLOW
          /// ==========================
          return const MainNavigationView();
        });
      },
    );
  }
}
