import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:boicell/app/data/controllers/order_controller.dart';

class OrderHistoryView extends StatelessWidget {
  const OrderHistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<OrderController>();

    // ⬅️ Ambil data riwayat setelah widget ter-render
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchCompletedOrders();
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Transaksi'),
        centerTitle: true,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (controller.completedOrders.isEmpty) {
          return const Center(
            child: Text('Belum ada transaksi selesai'),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.completedOrders.length,
          itemBuilder: (context, index) {
            final order = controller.completedOrders[index];

            return _HistoryCard(
              orderId: order['id']?.toString() ?? '-',
              title: order['product_name'] ?? '-',
              date: order['created_at']
                      ?.toString()
                      .substring(0, 10) ??
                  '-',
              price: order['total_price'] ?? 0,
            );
          },
        );
      }),
    );
  }
}

//////////////////////////////////////////////////
/// HISTORY CARD
//////////////////////////////////////////////////
class _HistoryCard extends StatelessWidget {
  final String orderId;
  final String title;
  final String date;
  final int price;

  const _HistoryCard({
    required this.orderId,
    required this.title,
    required this.date,
    required this.price,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: cs.outline.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// HEADER
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                orderId,
                style: TextStyle(
                  fontSize: 12,
                  color: cs.onSurface.withValues(alpha: 0.6),
                ),
              ),
              const _StatusBadge(),
            ],
          ),

          const SizedBox(height: 8),

          /// TITLE
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          /// DATE
          Text(
            date,
            style: TextStyle(
              fontSize: 12,
              color: cs.onSurface.withValues(alpha: 0.6),
            ),
          ),

          const SizedBox(height: 12),

          /// PRICE
          Text(
            'Rp $price',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: cs.primary,
            ),
          ),
        ],
      ),
    );
  }
}

//////////////////////////////////////////////////
/// STATUS BADGE
//////////////////////////////////////////////////
class _StatusBadge extends StatelessWidget {
  const _StatusBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.green.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text(
        'Selesai',
        style: TextStyle(
          fontSize: 12,
          color: Colors.green,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
