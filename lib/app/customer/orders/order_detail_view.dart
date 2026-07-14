import 'package:flutter/material.dart';
import 'package:get/get.dart';

class OrderDetailView extends StatelessWidget {
  const OrderDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final args = Get.arguments;

    /// 🔎 DEBUG LOG (SESUAI PERMINTAAN)
    debugPrint('🚨 args type = ${args.runtimeType}');
    debugPrint('📦 args data = $args');

    /// ❌ VALIDASI ARGUMENT
    if (args == null || args is! Map<String, dynamic>) {
      return const Scaffold(
        body: Center(
          child: Text('Data pesanan tidak valid'),
        ),
      );
    }

    final Map<String, dynamic> order = args;

    final cs = Theme.of(context).colorScheme;

    /// DETEKSI JENIS ORDER
    final bool isServiceOrder = order['order_type'] == 'service';

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surface,
        elevation: 0,
        foregroundColor: cs.onSurface,
        title: const Text(
          'Detail Pesanan',
          style: TextStyle(fontSize: 16),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _OrderInfoCard(
              order: order,
              isServiceOrder: isServiceOrder,
            ),
            const SizedBox(height: 16),
            _ProgressCard(status: order['status']),
            const SizedBox(height: 16),
            if (isServiceOrder) ...[
              _TechnicianCard(order: order),
              const SizedBox(height: 16),
            ],
            const _WarrantyCard(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

//////////////////////////////////////////////////
/// ORDER INFO CARD (UI TETAP)
//////////////////////////////////////////////////
class _OrderInfoCard extends StatelessWidget {
  final Map<String, dynamic> order;
  final bool isServiceOrder;

  const _OrderInfoCard({
    required this.order,
    required this.isServiceOrder,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.primary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _item('Nomor Pesanan', order['id']),
          _item(
            'Jenis Pesanan',
            isServiceOrder ? 'Servis Handphone' : 'Beli HP Second',
          ),
          _item('Produk', order['product_name']),
          if (isServiceOrder)
            _item('Kerusakan', order['damage_desc'] ?? '-'),
          _item('Status', order['status']),
          const SizedBox(height: 8),
          _StatusBadge(status: order['status']),
        ],
      ),
    );
  }

  Widget _item(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value?.toString() ?? '-',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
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
  final String? status;

  const _StatusBadge({this.status});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: cs.secondary,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          status ?? 'Diproses',
          style: TextStyle(
            color: cs.onSecondary,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}

//////////////////////////////////////////////////
/// PROGRESS (AUTO DARI STATUS DB)
//////////////////////////////////////////////////
class _ProgressCard extends StatelessWidget {
  final String? status;

  const _ProgressCard({this.status});

  @override
  Widget build(BuildContext context) {
    final step = _statusToStep(status);

    return _SurfaceCard(
      title: 'Proses',
      child: Column(
        children: [
          _ProgressItem(
            title: 'Pesanan Diterima',
            subtitle: 'Pesanan berhasil dibuat',
            isDone: step >= 1,
          ),
          _ProgressItem(
            title: 'Diproses',
            subtitle: 'Pesanan sedang diproses',
            isDone: step >= 2,
          ),
          _ProgressItem(
            title: 'Selesai',
            subtitle: 'Pesanan selesai',
            isDone: step >= 3,
            isLast: true,
          ),
        ],
      ),
    );
  }

  int _statusToStep(String? status) {
    switch (status) {
      case 'processing':
        return 2;
      case 'completed':
        return 3;
      default:
        return 1;
    }
  }
}

class _ProgressItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool isDone;
  final bool isLast;

  const _ProgressItem({
    required this.title,
    required this.subtitle,
    this.isDone = false,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final color = isDone ? Colors.green : cs.outline;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
              child: isDone
                  ? const Icon(Icons.check, size: 16, color: Colors.white)
                  : null,
            ),
            if (!isLast)
              Container(width: 2, height: 40, color: color),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w500)),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(
                        color: cs.onSurface.withValues(alpha: 0.6),
                      ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

//////////////////////////////////////////////////
/// TEKNISI (SERVICE ONLY)
//////////////////////////////////////////////////
class _TechnicianCard extends StatelessWidget {
  final Map<String, dynamic> order;

  const _TechnicianCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final name = order['technician_name'] ?? 'Belum Ditentukan';

    return _SurfaceCard(
      title: 'Teknisi',
      child: Row(
        children: [
          CircleAvatar(child: Text(name[0])),
          const SizedBox(width: 12),
          Text(name,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

//////////////////////////////////////////////////
/// GARANSI
//////////////////////////////////////////////////
class _WarrantyCard extends StatelessWidget {
  const _WarrantyCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Garansi 90 Hari',
              style: TextStyle(
                  fontWeight: FontWeight.bold, color: Colors.green)),
          SizedBox(height: 6),
          Text('Garansi berlaku setelah pesanan selesai',
              style: TextStyle(color: Colors.green)),
        ],
      ),
    );
  }
}

//////////////////////////////////////////////////
/// SURFACE CARD
//////////////////////////////////////////////////
class _SurfaceCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SurfaceCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outline.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w600)),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
