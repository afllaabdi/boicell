import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class OrderController extends GetxController {
  final SupabaseClient supabase = Supabase.instance.client;

  /// ==========================
  /// STATE
  /// ==========================
  final orders = <Map<String, dynamic>>[].obs; // pesanan aktif
  final completedOrders = <Map<String, dynamic>>[].obs; // riwayat selesai
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchOrders(); // default: pesanan aktif
  }

  /// ==========================
  /// AMBIL SEMUA PESANAN AKTIF
  /// (SELURUH STATUS KECUALI SELESAI)
  /// ==========================
  Future<void> fetchOrders() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      isLoading.value = true;

      final data = await supabase
          .from('orders')
          .select()
          .eq('user_id', user.id)
          .neq('status', 'completed')
          .order('created_at', ascending: false);

      orders.assignAll(
        List<Map<String, dynamic>>.from(data),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }

  /// ==========================
  /// AMBIL RIWAYAT TRANSAKSI
  /// (STATUS = SELESAI)
  /// ==========================
  Future<void> fetchCompletedOrders() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;

    try {
      isLoading.value = true;

      final data = await supabase
          .from('orders')
          .select()
          .eq('user_id', user.id)
          .eq('status', 'completed')
          .order('created_at', ascending: false);

      completedOrders.assignAll(
        List<Map<String, dynamic>>.from(data),
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
