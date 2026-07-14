import 'dart:async';
import 'package:boicell/app/admin/navigation/admin_navigation_view.dart';
import 'package:boicell/app/content/splash/controller/admin_splash_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AdminSplashView extends StatefulWidget {
  const AdminSplashView({super.key});

  @override
  State<AdminSplashView> createState() => _AdminSplashViewState();
}

class _AdminSplashViewState extends State<AdminSplashView>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  final splashController = Get.find<AdminSplashController>();

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    );

    _fadeAnimation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeIn,
      ),
    );

    _controller.forward();

    Timer(const Duration(milliseconds: 1500), () {
      /// 🔐 TANDAI SPLASH SUDAH DITAMPILKAN
      splashController.markShown();

      Get.offAll(
        () => const AdminNavigationView(),
        transition: Transition.fade,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                /// LOGO
                Icon(
                  Icons.build_circle,
                  size: 96,
                  color: Colors.white,
                ),
                SizedBox(height: 20),
                Text(
                  "Boicell Technician",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  "Admin & Service Dashboard",
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
