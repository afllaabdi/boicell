import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:boicell/app/auth/views/auth_gate.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  late final Animation<double> _fadeAnimation;
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    /// ==========================
    /// ANIMATION CONTROLLER
    /// ==========================
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );

    _controller.forward();

    /// ==========================
    /// DELAY → AUTH GATE
    /// ==========================
    _timer = Timer(const Duration(milliseconds: 1800), () {
      if (!mounted) return;
      Get.offAll(
        () => const AuthGate(),
        transition: Transition.fade,
      );
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    /// ==========================
    /// PRELOAD LOGO (PNG)
    /// ==========================
    precacheImage(
      const AssetImage('assets/images/logo_boicell.png'),
      context,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF005478), // Boicell Primary
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                /// ==========================
                /// LOGO APLIKASI (PNG)
                /// ==========================
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                  ),
                  child: Image.asset(
                    'assets/images/logo_boicell.png',
                    width: 72,
                    height: 72,
                    fit: BoxFit.contain,
                  ),
                ),

                const SizedBox(height: 20),

                /// ==========================
                /// APP NAME
                /// ==========================
                const Text(
                  "Boicell",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1.2,
                  ),
                ),

                const SizedBox(height: 8),

                /// ==========================
                /// TAGLINE
                /// ==========================
                const Text(
                  "Service & Marketplace HP",
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF80D9FF),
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
