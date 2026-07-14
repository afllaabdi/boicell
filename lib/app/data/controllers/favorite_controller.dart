import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FavoriteController extends GetxController {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// ==========================
  /// STATE
  /// ==========================
  final favorites = <String>{}.obs; // Set productId
  final isLoading = false.obs;

  /// ==========================
  /// LIFECYCLE
  /// ==========================
  @override
  void onInit() {
    super.onInit();

    /// 🔥 LISTEN AUTH STATE (SOLUSI UTAMA)
    _supabase.auth.onAuthStateChange.listen((data) {
      final session = data.session;

      if (session != null) {
        // User login / session ready
        loadFavorites();
      } else {
        // User logout
        favorites.clear();
      }
    });
  }

  /// ==========================
  /// LOAD FAVORITES FROM DB
  /// ==========================
  Future<void> loadFavorites() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    try {
      isLoading.value = true;

      final data = await _supabase
          .from('favorites')
          .select('product_id')
          .eq('user_id', user.id);

      favorites
        ..clear()
        ..addAll(
          data.map<String>((e) => e['product_id'] as String),
        );
    } catch (e) {
      debugPrint('LOAD FAVORITE ERROR: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// ==========================
  /// CHECK FAVORITE
  /// ==========================
  bool isFavorite(String productId) {
    return favorites.contains(productId);
  }

  /// ==========================
  /// TOGGLE FAVORITE
  /// ==========================
  Future<void> toggleFavorite(String productId) async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      Get.snackbar(
        'Login Diperlukan',
        'Silakan login untuk menyimpan favorit',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      if (isFavorite(productId)) {
        // REMOVE FAVORITE
        await _supabase
            .from('favorites')
            .delete()
            .eq('user_id', user.id)
            .eq('product_id', productId);

        favorites.remove(productId);
      } else {
        // ADD FAVORITE
        await _supabase.from('favorites').insert({
          'user_id': user.id,
          'product_id': productId,
        });

        favorites.add(productId);
      }
    } catch (e) {
      debugPrint('FAVORITE ERROR: $e');

      Get.snackbar(
        'Favorit Gagal',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}
