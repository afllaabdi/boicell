import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../../data/services/auth_service.dart';
import '../views/login_view.dart';

class AuthController extends GetxController {
  final SupabaseClient supabase = Supabase.instance.client;
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  final isLoading = false.obs;

  // 🔥 STATE ROLE
  final role = RxnString();
  final isLoadingRole = true.obs;

  /// ==========================
  /// ON INIT (WAJIB)
  /// ==========================
  @override
  void onInit() {
    super.onInit();

    debugPrint('🟡 AuthController onInit');
    debugPrint(
      '🟡 currentSession = ${supabase.auth.currentSession?.user.id}',
    );

    if (supabase.auth.currentSession != null) {
      debugPrint('🟢 Session exists, fetch role');
      fetchRoleWithRetry();
    } else {
      debugPrint('🔵 No session, skip role fetch');
      isLoadingRole.value = false;
    }
  }

  /// ==========================
  /// LOGIN (WITH BANNER ERROR)
  /// ==========================
  Future<bool> login(String email, String password) async {
    try {
      isLoading.value = true;

      debugPrint('🟡 LOGIN START');
      debugPrint('🟡 email = $email');

      await AuthService.login(
        email: email,
        password: password,
      );

      debugPrint(
        '🟢 LOGIN SUCCESS | session = ${supabase.auth.currentSession?.user.id}',
      );

      /// 🔥 GENERATE & SAVE FCM TOKEN (MINIMAL, AMAN)
      await _saveFcmToken();

      /// 🔥 SETELAH LOGIN → AMBIL ROLE
      await fetchRoleWithRetry();

      return true;
    } on AuthException catch (e) {
      debugPrint('🔴 AUTH ERROR = ${e.message}');

      final msg = e.message.toLowerCase();

      if (msg.contains('invalid login credentials')) {
        Get.snackbar(
          'Password Salah',
          'Password yang kamu masukkan salah',
          snackPosition: SnackPosition.TOP,
          backgroundColor: const Color(0xFFD32F2F),
          colorText: Colors.white,
          icon: const Icon(Icons.lock_outline, color: Colors.white),
        );
      } else if (msg.contains('email') && msg.contains('not')) {
        Get.snackbar(
          'Email Tidak Terdaftar',
          'Email belum terdaftar di sistem',
          snackPosition: SnackPosition.TOP,
          backgroundColor: const Color(0xFFF57C00),
          colorText: Colors.white,
          icon:
              const Icon(Icons.warning_amber_rounded, color: Colors.white),
        );
      } else {
        Get.snackbar(
          'Login Gagal',
          e.message,
          snackPosition: SnackPosition.TOP,
          backgroundColor: const Color(0xFF455A64),
          colorText: Colors.white,
        );
      }

      return false;
    } catch (e) {
      debugPrint('🔴 LOGIN ERROR = $e');

      Get.snackbar(
        'Login Gagal',
        'Terjadi kesalahan, silakan coba lagi',
        snackPosition: SnackPosition.TOP,
        backgroundColor: const Color(0xFF455A64),
        colorText: Colors.white,
      );

      return false;
    } finally {
      isLoading.value = false;
      debugPrint('🟡 LOGIN END');
    }
  }

  /// ==========================
  /// SAVE FCM TOKEN (TAMBAHAN SAJA)
  /// ==========================
  Future<void> _saveFcmToken() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      final token = await _fcm.getToken();
      debugPrint('🔥 FCM TOKEN = $token');

      if (token == null) return;

      await supabase.from('user_tokens').upsert({
        'user_id': user.id,
        'fcm_token': token,
        'updated_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('⚠️ FAILED SAVE FCM TOKEN: $e');
    }
  }

  /// ==========================
  /// FETCH ROLE DENGAN RETRY
  /// ==========================
  Future<void> fetchRoleWithRetry() async {
    debugPrint('🟡 FETCH ROLE START');

    isLoadingRole.value = true;
    role.value = null;

    final user = supabase.auth.currentUser;
    if (user == null) {
      debugPrint('🔴 fetchRole aborted: user == null');
      isLoadingRole.value = false;
      return;
    }

    debugPrint('🟡 Fetch role for userId = ${user.id}');

    for (int i = 0; i < 6; i++) {
      final data = await supabase
          .from('profiles')
          .select('role')
          .eq('id', user.id)
          .maybeSingle();

      final fetchedRole =
          data?['role']?.toString().trim().toLowerCase();

      debugPrint('🔎 TRY $i | role from DB = $fetchedRole');

      if (fetchedRole != null) {
        role.value = fetchedRole;
        debugPrint('🟢 ROLE SET = $fetchedRole');
        break;
      }

      await Future.delayed(const Duration(milliseconds: 300));
    }

    role.value ??= 'customer';
    debugPrint('🟡 FINAL ROLE = ${role.value}');

    isLoadingRole.value = false;
    debugPrint('🟢 FETCH ROLE END');
  }

  /// ==========================
  /// REGISTER BASIC
  /// ==========================
  Future<void> register(String email, String password) async {
    try {
      isLoading.value = true;
      debugPrint('🟡 REGISTER START');

      await AuthService.register(
        email: email,
        password: password,
      );

      debugPrint('🟢 REGISTER SUCCESS');
      Get.offAll(() => LoginView());
    } catch (e) {
      debugPrint('🔴 REGISTER ERROR = $e');
      Get.snackbar('Register Gagal', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  /// ==========================
  /// REGISTER + PROFILE
  /// ==========================
  Future<void> registerWithProfile({
    required String email,
    required String password,
    required String name,
    File? avatarFile,
  }) async {
    try {
      isLoading.value = true;
      debugPrint('🟡 REGISTER WITH PROFILE START');

      await AuthService.registerWithProfile(
        email: email,
        password: password,
        name: name,
        avatarFile: avatarFile,
      );

      debugPrint('🟢 REGISTER WITH PROFILE SUCCESS');
      Get.offAll(() => LoginView());
    } catch (e) {
      debugPrint('🔴 REGISTER PROFILE ERROR = $e');
      Get.snackbar('Register Gagal', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  /// ==========================
  /// LOGOUT
  /// ==========================
  Future<void> logout() async {
    debugPrint('🟡 LOGOUT');
    role.value = null;
    await AuthService.logout();
    Get.offAll(() => LoginView());
  }
}
