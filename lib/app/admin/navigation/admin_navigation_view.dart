import 'package:boicell/app/admin/home/admin_home_view.dart';
import 'package:boicell/app/admin/orders/admin_order_view.dart';
import 'package:boicell/app/customer/chat_teknisi/chat_teknisi_view.dart';
import 'package:boicell/app/customer/profile/profile_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';


class AdminNavigationView extends StatelessWidget {
  const AdminNavigationView({super.key});

  @override
  Widget build(BuildContext context) {
    final AdminNavController controller =
        Get.put(AdminNavController());

    return Obx(() {
      return Scaffold(
        body: IndexedStack(
          index: controller.currentIndex.value,
          children: const [
            AdminDashboardView(), // 0️⃣ Dashboard
            AdminOrderView(),     // 1️⃣ Orders Admin
            ChatTeknisiView(),    // 2️⃣ Chat Teknisi
            ProfileView(),        // 3️⃣ Profile
          ],
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: controller.currentIndex.value,
          onTap: controller.changeTab,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long),
              label: 'Orders',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.chat_bubble_outline),
              label: 'Chat',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              label: 'Profile',
            ),
          ],
        ),
      );
    });
  }
}

class AdminNavController extends GetxController {
  final currentIndex = 0.obs;

  void changeTab(int index) {
    currentIndex.value = index;
  }
}
