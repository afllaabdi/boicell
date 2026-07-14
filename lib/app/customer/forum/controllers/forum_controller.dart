import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/forum_message.dart';

class ForumController extends GetxController {
  final _supabase = Supabase.instance.client;

  final messages = <ForumMessage>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadInitial();
    _listenRealtime();
  }

  /// LOAD CHAT AWAL (URUT DARI LAMA → BARU)
  Future<void> _loadInitial() async {
    final res = await _supabase
        .from('forum_messages')
        .select()
        .order('created_at', ascending: true)
        .limit(100);

    messages.assignAll(
      res.map<ForumMessage>((e) => ForumMessage.fromJson(e)),
    );
  }

  /// KIRIM PESAN (OPTIMISTIC UI)
  Future<void> send(String text) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    final tempId = DateTime.now().millisecondsSinceEpoch.toString();

    final tempMsg = ForumMessage(
      id: tempId,
      userId: user.id,
      userName: user.email ?? 'User',
      message: text,
      createdAt: DateTime.now(),
      status: 'sending',
    );

    /// ⬇️ TAMBAH DI BAWAH (WA STYLE)
    messages.add(tempMsg);
    messages.refresh();

    try {
      final res = await _supabase
          .from('forum_messages')
          .insert({
            'user_id': user.id,
            'user_name': user.email,
            'message': text,
            'status': 'sent',
          })
          .select()
          .single();

      final index = messages.indexWhere((m) => m.id == tempId);
      if (index != -1) {
        messages[index] = ForumMessage.fromJson(res);
        messages.refresh();
      }
    } catch (_) {
      final index = messages.indexWhere((m) => m.id == tempId);
      if (index != -1) {
        messages[index] =
            messages[index].copyWith(status: 'failed');
        messages.refresh();
      }
    }
  }

  /// REALTIME LISTENER
  void _listenRealtime() {
    _supabase
        .channel('forum-realtime')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'forum_messages',
          callback: (payload) {
            final msg =
                ForumMessage.fromJson(payload.newRecord);

            if (messages.any((m) => m.id == msg.id)) return;

            messages.add(msg); // ⬇️ selalu di bawah
            messages.refresh();
          },
        )
        .subscribe();
  }
}
