import 'package:boicell/app/customer/views/customer_location_view.dart';
import 'package:boicell/app/customer/help/views/help_view.dart';
import 'package:boicell/app/customer/orders/views/order_history_view.dart';
import 'package:boicell/app/customer/settings/settings_view.dart';
import 'package:boicell/app/customer/warranty/views/warranty_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../auth/views/login_view.dart';
import '../../data/services/auth_service.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  /// ==========================
  /// GET PROFILE FROM SUPABASE
  /// ==========================
  Future<Map<String, dynamic>?> _getProfile() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return null;

    final data = await Supabase.instance.client
        .from('profiles')
        .select('name, avatar_url')
        .eq('id', user.id)
        .single();

    return data;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          /// ==========================
          /// PROFILE BANNER
          /// ==========================
          FutureBuilder<Map<String, dynamic>?>(
            future: _getProfile(),
            builder: (context, snapshot) {
              final email =
                  Supabase.instance.client.auth.currentUser?.email ?? '-';

              if (snapshot.connectionState == ConnectionState.waiting) {
                return _ProfileBanner(
                  name: 'Loading...',
                  email: '',
                  avatarUrl: null,
                );
              }

              final profile = snapshot.data;
              return _ProfileBanner(
                name: profile?['name'] ?? 'User',
                email: email,
                avatarUrl: profile?['avatar_url'],
              );
            },
          ),

          const SizedBox(height: 16),

          _ProfileMenu(
            icon: Icons.receipt_long,
            title: 'Riwayat Transaksi',
            onTap: () {
              Get.to(
                () => const OrderHistoryView(),
                transition: Transition.rightToLeft,
              );
            },
          ),

          _ProfileMenu(
            icon: Icons.location_on,
            title: 'Alamat Customer',
            onTap: () {
              Get.to(
                () => const CustomerLocationView(),
                transition: Transition.rightToLeft,
              );
            },
          ),

          _ProfileMenu(
            icon: Icons.verified,
            title: 'Garansi Saya',
            onTap: () {
              Get.to(() => const WarrantyView());
            },
          ),


          const SizedBox(height: 8),

          _ProfileMenu(
            icon: Icons.settings,
            title: 'Pengaturan Aplikasi',
            onTap: () {
              Get.to(() => SettingsView());
            },
          ),

            _ProfileMenu(
              icon: Icons.help_outline,
              title: 'Bantuan',
              onTap: () {
                Get.to(() => const HelpView());
              },
            ),


          const SizedBox(height: 8),

          /// ==========================
          /// LOGOUT
          /// ==========================
          _ProfileMenu(
            icon: Icons.logout,
            title: 'Keluar Akun',
            isLogout: true,
            onTap: () {
              _showLogoutDialog(context);
            },
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  /// ==========================
  /// LOGOUT CONFIRMATION
  /// ==========================
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Keluar Akun'),
        content: const Text('Apakah kamu yakin ingin keluar dari akun?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              Navigator.pop(context);

              await AuthService.logout();

              Get.offAll(
                () => LoginView(),
                transition: Transition.fade,
              );

              Get.snackbar(
                'Logout',
                'Berhasil keluar dari akun',
                snackPosition: SnackPosition.BOTTOM,
              );
            },
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }
}

/// ==========================
/// PROFILE BANNER
/// ==========================
class _ProfileBanner extends StatelessWidget {
  final String name;
  final String email;
  final String? avatarUrl;

  const _ProfileBanner({
    required this.name,
    required this.email,
    required this.avatarUrl,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    // 🎯 Warna teks disesuaikan dengan mode
    final textColor = isDark
        ? Colors.white.withValues(alpha: 0.85)
        : colorScheme.onPrimary;

    final subTextColor = isDark
        ? Colors.white.withValues(alpha: 0.65)
        : colorScheme.onPrimary.withValues(alpha: 0.8);

    return InkWell(
      onTap: () {
        Get.snackbar(
          'Profil',
          'Masuk ke pengaturan profil',
          snackPosition: SnackPosition.BOTTOM,
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        decoration: BoxDecoration(
          color: colorScheme.primary,
        ),
        child: Row(
          children: [
            /// AVATAR
            CircleAvatar(
              radius: 32,
              backgroundColor: isDark
                  ? Colors.white.withValues(alpha: 0.12)
                  : colorScheme.onPrimary.withValues(alpha: 0.15),
              backgroundImage:
                  avatarUrl != null && avatarUrl!.isNotEmpty
                      ? NetworkImage(avatarUrl!)
                      : null,
              child: avatarUrl == null || avatarUrl!.isEmpty
                  ? Icon(
                      Icons.person,
                      size: 36,
                      color: textColor,
                    )
                  : null,
            ),

            const SizedBox(width: 16),

            /// NAME & EMAIL
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: textColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    email,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: subTextColor,
                    ),
                  ),
                ],
              ),
            ),

            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: textColor.withValues(alpha: 0.7),
            ),
          ],
        ),
      ),
    );
  }
}


/// ==========================
/// PROFILE MENU ITEM
/// ==========================
class _ProfileMenu extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool isLogout;

  const _ProfileMenu({
    required this.icon,
    required this.title,
    required this.onTap,
    this.isLogout = false,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ListTile(
      leading: Icon(
        icon,
        color: isLogout ? Colors.red : colorScheme.primary,
      ),
      title: Text(
        title,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: isLogout
                  ? Colors.red
                  : colorScheme.onSurface,
              fontWeight:
                  isLogout ? FontWeight.w600 : FontWeight.w400,
            ),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios,
        size: 14,
        color: colorScheme.onSurface.withValues(alpha: 0.4),
      ),
      onTap: onTap,
    );
  }
}
