import 'package:boicell/app/customer/navigation/main_navigation_view.dart';
import 'package:boicell/app/data/services/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../marketplace/models/product_model.dart';

class CheckoutController extends GetxController {
  final SupabaseClient supabase = Supabase.instance.client;

  late Product product;

  final isReady = false.obs;
  final isLoading = false.obs;

  final TextEditingController addressController =
      TextEditingController();
  final TextEditingController damageController =
      TextEditingController();

  final selectedPayment = 'Transfer Bank'.obs;

  final List<String> paymentMethods = [
    'Transfer Bank',
    'E-Wallet',
    'COD',
  ];

  bool get isServiceOrder =>
      product.title.toLowerCase().contains('service') ||
      product.title.toLowerCase().contains('servis');

  @override
  void onInit() {
    super.onInit();

    debugPrint('🟡 CheckoutController onInit');

    debugPrint('🟡 Get.arguments = ${Get.arguments}');
    debugPrint('🟡 Get.arguments type = ${Get.arguments.runtimeType}');

    if (Get.arguments == null || Get.arguments is! Product) {
      debugPrint('❌ ARGUMENT INVALID');
      Get.back();
      Get.snackbar(
        'Error',
        'Produk tidak valid',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    product = Get.arguments as Product;

    debugPrint('✅ PRODUCT LOADED');
    debugPrint('➡️ id      : ${product.id}');
    debugPrint('➡️ title   : ${product.title}');
    debugPrint('➡️ brand   : ${product.brand}');
    debugPrint('➡️ price   : ${product.price}');
    debugPrint('➡️ thumbnail: ${product.thumbnail}');

    isReady.value = true;
  }

  Future<void> submitOrder() async {
    debugPrint('🟢 submitOrder CALLED');

    debugPrint('➡️ address = "${addressController.text}"');
    debugPrint('➡️ payment = ${selectedPayment.value}');
    debugPrint('➡️ isServiceOrder = $isServiceOrder');
    debugPrint('➡️ damage = "${damageController.text}"');

    if (addressController.text.isEmpty) {
      debugPrint('❌ ADDRESS EMPTY');
      Get.snackbar(
        'Peringatan',
        'Alamat pengiriman harus diisi',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    if (isServiceOrder && damageController.text.isEmpty) {
      debugPrint('❌ DAMAGE EMPTY (SERVICE)');
      Get.snackbar(
        'Peringatan',
        'Mohon jelaskan kerusakan',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final user = supabase.auth.currentUser;
    debugPrint('➡️ currentUser = $user');

    if (user == null) {
      debugPrint('❌ USER NULL');
      Get.snackbar(
        'Error',
        'User belum login',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    isLoading.value = true;
    debugPrint('🟡 START INSERT ORDER');

    try {
      final orderData = {
        'user_id': user.id,
        'product_id': product.id.toString(),
        'product_name': product.title,
        'product_price': product.price,
        'address': addressController.text,
        'payment_method': selectedPayment.value,
        'order_type': isServiceOrder ? 'service' : 'second',
        'damage_desc':
            isServiceOrder ? damageController.text : null,
        'status': 'pending',
      };

      debugPrint('📦 ORDER DATA = $orderData');

      await supabase.from('orders').insert(orderData);

      debugPrint('✅ INSERT SUCCESS');

      debugPrint('➡️ NAVIGATE TO /main');
      await NotificationService.showOrderSuccess();
      Get.offAll(() => const MainNavigationView());


      Get.snackbar(
        'Berhasil',
        'Pesanan berhasil dibuat',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e, s) {
      debugPrint('❌ INSERT ERROR: $e');
      debugPrintStack(stackTrace: s);

      Get.snackbar(
        'Order Gagal',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      isLoading.value = false;
      debugPrint('🟢 submitOrder FINISHED');
    }
  }

  @override
  void onClose() {
    debugPrint('🟡 CheckoutController onClose');
    addressController.dispose();
    damageController.dispose();
    super.onClose();
  }
}
