import 'package:boicell/app/data/services/order_realtime_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/controllers/bottom_nav_controller.dart';
import '../home/home_view.dart';
import '../marketplace/marketplace_view.dart';
import '../orders/order_status_view.dart';
import '../profile/profile_view.dart';
import '../../content/widgets/sticky_top_bar.dart';

class MainNavigationView extends StatefulWidget {
  const MainNavigationView({super.key});

  @override
  State<MainNavigationView> createState() =>
      _MainNavigationViewState();
}

class _MainNavigationViewState extends State<MainNavigationView> {
  late final BottomNavController controller;

  final List<Widget> pages = const [
    HomeView(),
    MarketplaceView(),
    OrderStatusView(),
    ProfileView(),
  ];

  final List<String> titles = const [
    'Boicell',
    'Marketplace',
    'Status Pesanan',
    'Profil',
  ];

  @override
  void initState() {
    super.initState();

    /// ==========================
    /// INIT CONTROLLER (AMAN)
    /// ==========================
    controller = Get.put(BottomNavController());

    /// ==========================
    /// REALTIME ORDER LISTENER (AMAN)
    /// ==========================
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;

    if (user != null) {
      OrderRealtimeService.listenOrderStatus(user.id);
      debugPrint(
        '🔔 Realtime Order Listener aktif untuk user ${user.id}',
      );
    } else {
      debugPrint(
        '⚠️ Realtime Order Listener TIDAK aktif (user null)',
      );
    }
  }

  @override
  void dispose() {
    /// ==========================
    /// STOP REALTIME LISTENER (AMAN)
    /// ==========================
    OrderRealtimeService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        /// ==========================
        /// STICKY TOP BAR (TIDAK DIUBAH)
        /// ==========================
        appBar: StickyTopBar(
          title: titles[controller.currentIndex.value],
          showActions: controller.currentIndex.value != 3,
        ),

        /// ==========================
        /// PAGE CONTENT + ANIMATION
        /// ==========================
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: Tween<double>(
                  begin: 0.98,
                  end: 1.0,
                ).animate(animation),
                child: child,
              ),
            );
          },
          child: IndexedStack(
            key: ValueKey(controller.currentIndex.value),
            index: controller.currentIndex.value,
            children: pages,
          ),
        ),

        /// ==========================
        /// BOTTOM NAV (TIDAK DIUBAH)
        /// ==========================
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: controller.currentIndex.value,
          onTap: controller.changeIndex,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: const Color(0xFF005478),
          unselectedItemColor: Colors.grey,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.shopping_cart),
              label: 'Marketplace',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long),
              label: 'Pesanan',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}
