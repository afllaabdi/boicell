import 'package:flutter/material.dart';

class HelpView extends StatelessWidget {
  const HelpView({super.key});

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bantuan'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _HelpSection(
            icon: Icons.shopping_cart_outlined,
            title: 'Cara Pemesanan Produk',
            content:
                '1. Masuk ke menu Marketplace.\n'
                '2. Pilih produk HP yang ingin dibeli.\n'
                '3. Tekan tombol "Beli".\n'
                '4. Konfirmasi pesanan dan tunggu proses selanjutnya.\n\n'
                'Produk yang dibeli akan memiliki garansi sesuai ketentuan Boicell.',
          ),
          SizedBox(height: 16),
          _HelpSection(
            icon: Icons.calendar_month,
            title: 'Cara Reservasi Servis',
            content:
                '1. Pilih menu Reservasi di halaman utama.\n'
                '2. Tentukan jenis servis yang dibutuhkan.\n'
                '3. Pilih tanggal dan waktu kedatangan.\n'
                '4. Datang ke cabang Boicell sesuai jadwal.\n\n'
                'Reservasi membantu mempercepat proses servis tanpa antre.',
          ),
          SizedBox(height: 16),
          _HelpSection(
            icon: Icons.verified_outlined,
            title: 'Garansi & Klaim',
            content:
                '• Setiap servis dan produk memiliki masa garansi.\n'
                '• Garansi hanya berlaku sesuai ketentuan.\n'
                '• Untuk klaim, datang ke cabang Boicell dengan bukti transaksi.\n\n'
                'Status garansi dapat dilihat di menu "Garansi Saya".',
          ),
          SizedBox(height: 16),
          _HelpSection(
            icon: Icons.location_on_outlined,
            title: 'Lokasi & Cabang',
            content:
                'Gunakan fitur "Lokasi Boicell" untuk mencari cabang terdekat '
                'berdasarkan lokasi Anda secara otomatis.',
          ),
          SizedBox(height: 16),
          _HelpSection(
            icon: Icons.support_agent,
            title: 'Hubungi Kami',
            content:
                'Jika Anda mengalami kendala, silakan hubungi:\n\n'
                '📞 Customer Service: 0812-XXXX-XXXX\n'
                '💬 Chat Teknisi melalui aplikasi\n'
                '📍 Datang langsung ke cabang Boicell terdekat',
          ),
          SizedBox(height: 32),
        ],
      ),
    );
  }
}

/// ==========================
/// HELP SECTION CARD
/// ==========================
class _HelpSection extends StatelessWidget {
  final IconData icon;
  final String title;
  final String content;

  const _HelpSection({
    required this.icon,
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: isDark ? 0.3 : 0.08,
            ),
            blurRadius: 6,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// HEADER
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: cs.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: cs.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          /// CONTENT
          Text(
            content,
            style: theme.textTheme.bodySmall?.copyWith(
              color: cs.onSurface.withValues(alpha: 0.75),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
