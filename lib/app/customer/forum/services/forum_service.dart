import 'package:supabase_flutter/supabase_flutter.dart';

class ForumService {
  static final _supabase = Supabase.instance.client;

  /// ==========================
  /// LOAD CHAT AWAL
  /// ==========================
  static Future<List<Map<String, dynamic>>> fetchMessages({
    int limit = 50,
  }) async {
    final res = await _supabase
        .from('forum_messages')
        .select()
        .order('created_at', ascending: true) // ⬅️ PENTING
        .limit(limit);

    return List<Map<String, dynamic>>.from(res);
  }

  /// ==========================
  /// KIRIM PESAN
  /// ==========================
  static Future<Map<String, dynamic>> sendMessage({
    required String message,
  }) async {
    final user = _supabase.auth.currentUser!;
    final profile = await _supabase
        .from('profiles')
        .select('name, avatar_url')
        .eq('id', user.id)
        .single();

    final res = await _supabase
        .from('forum_messages')
        .insert({
          'user_id': user.id,
          'user_name': profile['name'] ?? user.email,
          'avatar_url': profile['avatar_url'],
          'message': message,
          'status': 'sent',
        })
        .select()
        .single();

    return res;
  }

  /// ==========================
  /// REALTIME LISTENER
  /// ==========================
  static RealtimeChannel subscribe({
    required void Function(Map<String, dynamic>) onInsert,
  }) {
    return _supabase
        .channel('forum-realtime')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'forum_messages',
          callback: (payload) {
            onInsert(payload.newRecord);
          },
        )
        .subscribe();
  }
}
