import 'package:supabase_flutter/supabase_flutter.dart';
import 'notification_service.dart';

class OrderRealtimeService {
  static final SupabaseClient _supabase =
      Supabase.instance.client;

  static RealtimeChannel? _channel;

  /// 🔔 LISTEN STATUS PESANAN USER
  static void listenOrderStatus(String userId) {
    _channel = _supabase
        .channel('order-status-$userId')
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'orders',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: userId,
          ),
          callback: (payload) {
            final oldStatus =
                payload.oldRecord['status'];
            final newStatus =
                payload.newRecord['status'];

            // 🔄 HANYA JIKA STATUS BENAR-BENAR BERUBAH
            if (oldStatus != newStatus) {
              NotificationService.showStatusChanged(
                productName:
                    payload.newRecord['product_name']
                        ?.toString() ??
                    'Pesanan',
                status: newStatus?.toString() ?? '',
              );
            }
          },
        )
        .subscribe();
  }

  /// 🧹 HENTIKAN LISTENER (OPTIONAL)
  static void dispose() {
    _channel?.unsubscribe();
    _channel = null;
  }
}
