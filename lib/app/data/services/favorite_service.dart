import 'package:supabase_flutter/supabase_flutter.dart';

class FavoriteService {
  static final _supabase = Supabase.instance.client;

  /// CEK FAVORITE
  static Future<bool> isFavorite(String productId) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return false;

    final res = await _supabase
        .from('favorites')
        .select('id')
        .eq('user_id', user.id)
        .eq('product_id', productId)
        .maybeSingle();

    return res != null;
  }

  /// TAMBAH FAVORITE
  static Future<void> addFavorite(String productId) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw 'User belum login';

    await _supabase.from('favorites').insert({
      'user_id': user.id,
      'product_id': productId,
    });
  }

  /// HAPUS FAVORITE
  static Future<void> removeFavorite(String productId) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw 'User belum login';

    await _supabase
        .from('favorites')
        .delete()
        .eq('user_id', user.id)
        .eq('product_id', productId);
  }

  /// AMBIL SEMUA FAVORITE ID
  static Future<List<String>> getFavoriteIds() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return [];

    final res = await _supabase
        .from('favorites')
        .select('product_id')
        .eq('user_id', user.id);

    return res
        .map<String>((e) => e['product_id'] as String)
        .toList();
  }
}
