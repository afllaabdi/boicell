import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

class AdminOrderView extends StatefulWidget {
  const AdminOrderView({super.key});

  @override
  State<AdminOrderView> createState() => _AdminOrderViewState();
}

class _AdminOrderViewState extends State<AdminOrderView> {
  final supabase = Supabase.instance.client;

  List<Map<String, dynamic>> orders = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  /// ==========================
  /// LOAD ORDERS
  /// ==========================
  Future<void> _loadOrders() async {
    try {
      final data = await supabase
          .from('orders')
          .select(
            'id, product_name, product_price, status, created_at',
          )
          .order('created_at', ascending: false);

      setState(() {
        orders = List<Map<String, dynamic>>.from(data);
        isLoading = false;
        errorMessage = null;
      });
    } catch (e) {
      debugPrint('LOAD ORDER ERROR: $e');
      setState(() {
        isLoading = false;
        errorMessage = 'Gagal memuat pesanan';
      });
    }
  }

  /// ==========================
  /// UPDATE STATUS
  /// ==========================
  Future<void> _updateStatus(String orderId, String newStatus) async {
    try {
      await supabase
          .from('orders')
          .update({'status': newStatus})
          .eq('id', orderId);

      _loadOrders();
    } catch (e) {
      debugPrint('UPDATE STATUS ERROR: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal mengupdate status'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pesanan'),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(child: Text(errorMessage!))
              : orders.isEmpty
                  ? const Center(child: Text('Belum ada pesanan'))
                  : RefreshIndicator(
                      onRefresh: _loadOrders,
                      child: ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: orders.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          return _OrderTile(
                            order: orders[index],
                            onUpdateStatus: _updateStatus,
                          );
                        },
                      ),
                    ),
    );
  }
}

/// ==========================
/// ORDER TILE
/// ==========================
class _OrderTile extends StatelessWidget {
  final Map<String, dynamic> order;
  final Function(String, String) onUpdateStatus;

  const _OrderTile({
    required this.order,
    required this.onUpdateStatus,
  });

  @override
  Widget build(BuildContext context) {
    Color statusColor;
    String? nextStatus;
    String nextLabel = '';

    switch (order['status']) {
      case 'pending':
        statusColor = Colors.orange;
        nextStatus = 'processing';
        nextLabel = 'Terima Pesanan';
        break;
      case 'processing':
        statusColor = Colors.blue;
        nextStatus = 'completed';
        nextLabel = 'Selesaikan';
        break;
      default:
        statusColor = Colors.green;
        nextStatus = null;
    }

    final date = DateFormat('dd MMM yyyy • HH:mm')
        .format(DateTime.parse(order['created_at']));

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context)
              .colorScheme
              .outline
              .withValues(alpha: 0.12),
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
                order['product_name'] ?? 'Produk',
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              _StatusBadge(
                label: order['status'],
                color: statusColor,
              ),
            ],
          ),

          const SizedBox(height: 6),

          /// PRICE
          Text(
            NumberFormat.currency(
              locale: 'id',
              symbol: 'Rp ',
              decimalDigits: 0,
            ).format(order['product_price'] ?? 0),
            style: Theme.of(context).textTheme.bodySmall,
          ),

          const SizedBox(height: 4),

          /// DATE
          Text(
            date,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.6),
                ),
          ),

          /// ACTION
          if (nextStatus != null) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () =>
                    onUpdateStatus(order['id'], nextStatus!),
                child: Text(nextLabel),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// ==========================
/// STATUS BADGE
/// ==========================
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
          const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
