import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  static final _supabase = Supabase.instance.client;

  /// ==========================
  /// REGISTER (BASIC)
  /// ==========================
  static Future<void> register({
    required String email,
    required String password,
  }) async {
    final response = await _supabase.auth.signUp(
      email: email,
      password: password,
    );

    if (response.user == null) {
      throw Exception('Register gagal');
    }
  }

  /// ==========================
  /// REGISTER + PROFILE
  /// ==========================
  static Future<void> registerWithProfile({
    required String email,
    required String password,
    required String name,
    File? avatarFile,
  }) async {
    /// 1️⃣ REGISTER AUTH
    final response = await _supabase.auth.signUp(
      email: email,
      password: password,
    );

    final user = response.user;
    if (user == null) {
      throw Exception('Register gagal');
    }

    String? avatarUrl;

    /// 2️⃣ UPLOAD FOTO (OPSIONAL)
    if (avatarFile != null) {
      final filePath = 'avatars/${user.id}.jpg';

      await _supabase.storage.from('avatars').upload(
            filePath,
            avatarFile,
            fileOptions: const FileOptions(upsert: true),
          );

      avatarUrl = _supabase.storage
          .from('avatars')
          .getPublicUrl(filePath);
    }

    /// 3️⃣ SIMPAN PROFILE
    await _supabase.from('profiles').insert({
      'id': user.id,
      'name': name,
      'avatar_url': avatarUrl,
    });
  }

  /// ==========================
  /// LOGIN
  /// ==========================
  static Future<void> login({
    required String email,
    required String password,
  }) async {
    final response = await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );

    if (response.user == null) {
      throw Exception('Login gagal');
    }
  }

  /// ==========================
  /// LOGOUT
  /// ==========================
  static Future<void> logout() async {
    await _supabase.auth.signOut();
  }

  /// ==========================
  /// CHECK LOGIN
  /// ==========================
  static bool isLoggedIn() {
    return _supabase.auth.currentUser != null;
  }
}
