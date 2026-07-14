import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'firebase_options.dart';

import 'app/auth/controllers/auth_controller.dart';
import 'app/auth/views/auth_gate.dart';

import 'app/data/controllers/favorite_controller.dart';
import 'app/data/controllers/order_controller.dart';
import 'app/data/controllers/theme_controller.dart';

import 'app/data/services/onboarding_service.dart';
import 'app/data/services/notification_service.dart';

import 'app/content/onboarding/concentric_onboarding.dart';
import 'app/content/splash/splash_view.dart';
import 'app/content/splash/controller/admin_splash_controller.dart';

/// ==========================
/// 🔔 FCM BACKGROUND HANDLER
/// ==========================
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  /// 🔥 FIREBASE CORE
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  /// 🔔 FCM BACKGROUND
  FirebaseMessaging.onBackgroundMessage(
    _firebaseMessagingBackgroundHandler,
  );

  /// 🔔 NOTIFICATION SERVICE
  await NotificationService.init();

  /// 🌱 ENV
  await dotenv.load(fileName: ".env");

  /// 🧩 SUPABASE
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
  );

  /// 🚀 ONBOARDING CHECK
  final bool isFirstLaunch =
      await OnboardingService.isFirstLaunch();

  /// 🧠 GLOBAL CONTROLLERS
  Get.put(ThemeController(), permanent: true);
  Get.put(AuthController(), permanent: true);
  Get.put(FavoriteController(), permanent: true);
  Get.put(OrderController(), permanent: true);
  Get.put(AdminSplashController(), permanent: true);

  runApp(MyApp(isFirstLaunch: isFirstLaunch));
}

class MyApp extends StatelessWidget {
  final bool isFirstLaunch;

  const MyApp({
    super.key,
    required this.isFirstLaunch,
  });

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();

    return Obx(
      () => GetMaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Boicell',

        /// ==========================
        /// 🌈 THEME
        /// ==========================
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: const ColorScheme.light(
            primary: Color(0xFF005478),
            secondary: Color(0xFF0078AB),
            surface: Colors.white,
            onSurface: Colors.black,
          ),
          scaffoldBackgroundColor: const Color(0xFFEDF9FF),
        ),

        darkTheme: ThemeData(
          useMaterial3: true,
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFF005478),
            secondary: Color(0xFF80D9FF),
            surface: Color(0xFF121212),
            onSurface: Colors.white,
          ),
          scaffoldBackgroundColor: const Color(0xFF0F172A),
        ),

        themeMode: themeController.isDarkMode.value
            ? ThemeMode.dark
            : ThemeMode.light,

        /// ==========================
        /// 🧭 ROUTING
        /// ==========================
        initialRoute: isFirstLaunch ? '/onboarding' : '/splash',

        getPages: [
          /// 🔹 ONBOARDING
          GetPage(
            name: '/onboarding',
            page: () => const ConcentricAnimationOnboarding(),
          ),

          /// 🔹 SPLASH
          GetPage(
            name: '/splash',
            page: () => const SplashView(),
          ),

          /// 🔹 AUTH GATE
          GetPage(
            name: '/auth',
            page: () => const AuthGate(),
          ),
        ],
      ),
    );
  }
}
