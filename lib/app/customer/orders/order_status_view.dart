import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/controllers/order_controller.dart';
import 'order_detail_view.dart';

class OrderStatusView extends StatelessWidget {
  const OrderStatusView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<OrderController>();

    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(
          child: CircularProgressIndicator(),
        );
      }

      /// EMPTY STATE + PULL REFRESH
      if (controller.orders.isEmpty) {
        return RefreshIndicator(
          onRefresh: controller.fetchOrders,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: const [
              SizedBox(height: 200),
              Center(
                child: Text('Belum ada pesanan'),
              ),
            ],
          ),
        );
      }

      /// LIST + PULL REFRESH
      return RefreshIndicator(
        onRefresh: controller.fetchOrders,
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          itemCount: controller.orders.length,
          itemBuilder: (context, index) {
            final order = controller.orders[index];

            return OrderCard(
              orderId: order['id'].toString(),
              serviceType: order['product_name'] ?? '-',
              date: order['created_at']
                  .toString()
                  .substring(0, 10),
              status: _mapStatus(order['status']),
              onTap: () async {
                /// 🔁 REFRESH SAAT KEMBALI DARI DETAIL
                await Get.to(
                  () => const OrderDetailView(),
                  arguments: order,
                  transition: Transition.rightToLeft,
                );

                controller.fetchOrders();
              },
            );
          },
        ),
      );
    });
  }

  /// ==========================
  /// MAP STATUS STRING → ENUM
  /// ==========================
  static OrderStatus _mapStatus(String? status) {
    switch (status) {
      case 'processing':
        return OrderStatus.processing;
      case 'repairing':
        return OrderStatus.repairing;
      case 'completed':
        return OrderStatus.completed;
      case 'canceled':
        return OrderStatus.canceled;
      default:
        return OrderStatus.processing;
    }
  }
}

//////////////////////////////////////////////////
/// ENUM STATUS PESANAN
//////////////////////////////////////////////////
enum OrderStatus {
  processing,
  repairing,
  completed,
  canceled,
}

//////////////////////////////////////////////////
/// ORDER CARD
//////////////////////////////////////////////////
class OrderCard extends StatelessWidget {
  final String orderId;
  final String serviceType;
  final String date;
  final OrderStatus status;
  final VoidCallback onTap;

  const OrderCard({
    super.key,
    required this.orderId,
    required this.serviceType,
    required this.date,
    required this.status,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final textTheme = theme.textTheme;
    final statusData = _getStatusData(status);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: cs.outline.withValues(alpha: 0.3),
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
                style: textTheme.bodySmall?.copyWith(
                  color: cs.onSurface.withValues(alpha: 0.6),
                ),
              ),
              _StatusBadge(
                label: statusData.label,
                color: statusData.color,
              ),
            ],
          ),

          const SizedBox(height: 8),

          /// SERVICE
          Text(
            serviceType,
            style: textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 6),

          /// DATE
          Text(
            date,
            style: textTheme.bodySmall?.copyWith(
              color: cs.onSurface.withValues(alpha: 0.5),
            ),
          ),

          const SizedBox(height: 12),

          /// ACTION
          Align(
            alignment: Alignment.centerRight,
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Lihat Detail',
                      style: textTheme.bodySmall?.copyWith(
                        color: cs.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 12,
                      color: cs.primary,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// ==========================
  /// STATUS DATA
  /// ==========================
  _OrderStatusData _getStatusData(OrderStatus status) {
    switch (status) {
      case OrderStatus.processing:
        return const _OrderStatusData(
          label: 'Diproses',
          color: Colors.orange,
        );
      case OrderStatus.repairing:
        return const _OrderStatusData(
          label: 'Diperbaiki',
          color: Colors.blue,
        );
      case OrderStatus.completed:
        return const _OrderStatusData(
          label: 'Selesai',
          color: Colors.green,
        );
      case OrderStatus.canceled:
        return const _OrderStatusData(
          label: 'Dibatalkan',
          color: Colors.red,
        );
    }
  }
}

//////////////////////////////////////////////////
/// STATUS BADGE
//////////////////////////////////////////////////
class _StatusBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusBadge({
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w500,
            ),
      ),
    );
  }
}

//////////////////////////////////////////////////
/// STATUS DATA MODEL
//////////////////////////////////////////////////
class _OrderStatusData {
  final String label;
  final Color color;

  const _OrderStatusData({
    required this.label,
    required this.color,
  });
}
