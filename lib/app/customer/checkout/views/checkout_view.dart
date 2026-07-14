import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/checkout_controller.dart';

class CheckoutView extends GetView<CheckoutController> {
  const CheckoutView({super.key});

  @override
  Widget build(BuildContext context) {
    debugPrint('🟡 CheckoutView build()');

    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Obx(() {
      debugPrint(
        '🔵 Obx rebuild | isReady=${controller.isReady.value} | '
        'isLoading=${controller.isLoading.value}',
      );

      if (!controller.isReady.value) {
        debugPrint('⏳ Product not ready yet');
        return const Scaffold(
          body: Center(child: CircularProgressIndicator()),
        );
      }

      // ==========================
      // DEBUG STATE (AMAN)
      // ==========================
      debugPrint('✅ Product ready');
      debugPrint('➡️ title   : ${controller.product.title}');
      debugPrint('➡️ price   : ${controller.product.price}');
      debugPrint('➡️ service : ${controller.isServiceOrder}');
      debugPrint(
        '➡️ payment : ${controller.selectedPayment.value}',
      );

      return Scaffold(
        appBar: AppBar(
          title: const Text('Checkout'),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// ==========================
              /// ALAMAT
              /// ==========================
              Text(
                'Alamat Pengiriman',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: controller.addressController,
                maxLines: 3,
                onChanged: (v) =>
                    debugPrint('📝 Address changed: "$v"'),
                decoration: InputDecoration(
                  hintText: 'Masukkan alamat lengkap',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              /// ==========================
              /// PRODUK
              /// ==========================
              Text(
                'Produk',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ListTile(
                leading: Image.network(
                  controller.product.thumbnail,
                  width: 50,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) {
                    debugPrint('❌ Image load failed');
                    return const Icon(Icons.image_not_supported);
                  },
                ),
                title: Text(controller.product.title),
                subtitle:
                    Text('Rp ${controller.product.price}'),
              ),

              /// ==========================
              /// KERUSAKAN (SERVICE)
              /// ==========================
              if (controller.isServiceOrder) ...[
                const SizedBox(height: 24),
                Text(
                  'Jelaskan Kerusakan',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: controller.damageController,
                  maxLines: 3,
                  onChanged: (v) =>
                      debugPrint('📝 Damage: "$v"'),
                  decoration: InputDecoration(
                    hintText:
                        'Contoh: LCD retak, touchscreen tidak responsif',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 24),

              /// ==========================
              /// PAYMENT
              /// ==========================
              Text(
                'Metode Pembayaran',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Column(
                children: controller.paymentMethods.map((method) {
                  return RadioListTile<String>(
                    value: method,
                    groupValue:
                        controller.selectedPayment.value,
                    onChanged: (val) {
                      debugPrint('💳 Payment changed: $val');
                      if (val != null) {
                        controller.selectedPayment.value =
                            val;
                      }
                    },
                    title: Text(method),
                  );
                }).toList(),
              ),

              const SizedBox(height: 24),

              /// ==========================
              /// TOTAL
              /// ==========================
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cs.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total'),
                    Text(
                      'Rp ${controller.product.price}',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              /// ==========================
              /// BUTTON
              /// ==========================
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: controller.isLoading.value
                      ? null
                      : () {
                          debugPrint(
                            '🟢 BAYAR SEKARANG pressed',
                          );
                          controller.submitOrder();
                        },
                  child: controller.isLoading.value
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Bayar Sekarang'),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
