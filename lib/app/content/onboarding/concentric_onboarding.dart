import 'package:boicell/app/auth/views/login_view.dart';
import 'package:concentric_transition/concentric_transition.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/services/onboarding_service.dart';

/// ==========================
/// BOICELL COLOR PALETTE
/// ==========================
class BoicellColors {
  static const primary = Color(0xFF005478);
  static const secondary = Color(0xFF0078AB);
  static const accent = Color(0xFF80D9FF);
  static const backgroundSoft = Color(0xFFBFECFF);
}

/// ==========================
/// DATA ONBOARDING
/// ==========================
final List<PageData> pages = [
  const PageData(
    title: "Service & Marketplace HP Terpercaya",
    bgColor: BoicellColors.primary,
    textColor: Colors.white,
    isLogo: true,
  ),
  const PageData(
    title: "Konsultasi Langsung dengan Teknisi",
    bgColor: BoicellColors.secondary,
    textColor: Colors.white,
    icon: Icons.chat_bubble_outline,
  ),
  const PageData(
    title: "Beli & Servis HP Lebih Mudah",
    bgColor: BoicellColors.backgroundSoft,
    textColor: BoicellColors.primary,
    icon: Icons.shopping_cart_outlined,
  ),
];

/// ==========================
/// MAIN ONBOARDING PAGE
/// ==========================
class ConcentricAnimationOnboarding extends StatelessWidget {
  const ConcentricAnimationOnboarding({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      body: ConcentricPageView(
        itemCount: pages.length,
        colors: pages.map((p) => p.bgColor).toList(),
        radius: screenWidth * 0.12,
        scaleFactor: 2.2,
        onFinish: () async {
          await OnboardingService.completeOnboarding();
          Get.offAll(() => LoginView(), transition: Transition.fade);
        },
        nextButtonBuilder: (context) => Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Icon(
            Icons.navigate_next,
            size: screenWidth * 0.085,
            color: Colors.black,
          ),
        ),
        itemBuilder: (index) {
          final page = pages[index];
          return SafeArea(
            child: _Page(page: page),
          );
        },
      ),
    );
  }
}

/// ==========================
/// MODEL DATA
/// ==========================
class PageData {
  final String title;
  final IconData? icon;
  final Color bgColor;
  final Color textColor;
  final bool isLogo;

  const PageData({
    required this.title,
    required this.bgColor,
    required this.textColor,
    this.icon,
    this.isLogo = false,
  });
}

/// ==========================
/// SINGLE PAGE UI
/// ==========================
class _Page extends StatelessWidget {
  final PageData page;

  const _Page({required this.page});

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        /// ==========================
        /// LOGO / ICON (ANIMATED FIX)
        /// ==========================
        TweenAnimationBuilder<double>(
          tween: Tween(begin: page.isLogo ? 0.6 : 1.0, end: 1.0),
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeOutBack,
          builder: (context, scale, child) {
            return Transform.scale(
              scale: scale,
              child: Opacity(
                opacity: scale.clamp(0.0, 1.0),
                child: child,
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: page.textColor,
              boxShadow: page.isLogo
                  ? [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.25),
                        blurRadius: 24,
                        offset: const Offset(0, 12),
                      ),
                    ]
                  : null,
            ),
            child: page.isLogo
                ? Image.asset(
                    'assets/images/logo_boicell.png',
                    width: h * 0.13,
                    height: h * 0.13,
                    fit: BoxFit.contain,
                  )
                : Icon(
                    page.icon,
                    size: h * 0.1,
                    color: page.bgColor,
                  ),
          ),
        ),

        const SizedBox(height: 36),

        /// ==========================
        /// TITLE (FADE + SLIDE)
        /// ==========================
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 24, end: 0),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOut,
          builder: (context, offset, child) {
            return Transform.translate(
              offset: Offset(0, offset),
              child: Opacity(
                opacity: 1 - (offset / 24),
                child: child,
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              page.title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: page.textColor,
                fontSize: h * 0.035,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
