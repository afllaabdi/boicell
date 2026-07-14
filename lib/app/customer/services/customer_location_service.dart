import 'package:supabase_flutter/supabase_flutter.dart';

class CustomerLocationService {
  static final _supabase = Supabase.instance.client;

  static Future<void> saveLocation({
    required double latitude,
    required double longitude,
    required String address,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw 'User belum login';

    await _supabase.from('customer_locations').upsert({
      'user_id': user.id,
      'latitude': latitude,
      'longitude': longitude,
      'address': address,
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  static Future<Map<String, dynamic>?> getLocation() async {
    final user = _supabase.auth.currentUser;
    if (user == null) return null;

    final res = await _supabase
        .from('customer_locations')
        .select()
        .eq('user_id', user.id)
        .maybeSingle();

    return res;
  }
}
