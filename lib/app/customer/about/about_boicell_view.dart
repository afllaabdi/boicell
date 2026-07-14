import 'package:flutter/material.dart';

class AboutBoicellView extends StatelessWidget {
  const AboutBoicellView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tentang Boicell'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// ==========================
            /// HEADER
            /// ==========================
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: colorScheme.primary,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Boicell',
                    style: textTheme.titleLarge?.copyWith(
                      color: colorScheme.onPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Service & Marketplace HP Terpercaya',
                    style: textTheme.bodyMedium?.copyWith(
                      color:
                          colorScheme.onPrimary.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            /// ==========================
            /// ABOUT US
            /// ==========================
            Text(
              'Tentang Kami',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Boicell adalah platform layanan servis dan marketplace '
              'handphone yang hadir untuk memberikan solusi praktis, '
              'cepat, dan terpercaya bagi kebutuhan perangkat mobile Anda. '
              'Kami melayani berbagai jenis perbaikan smartphone, mulai dari '
              'kerusakan hardware hingga software, serta menyediakan '
              'marketplace HP second berkualitas dengan kondisi terjamin.',
              style: textTheme.bodyMedium,
            ),

            const SizedBox(height: 20),

            /// ==========================
            /// VISI
            /// ==========================
            Text(
              'Visi',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Menjadi platform layanan dan marketplace handphone '
              'terdepan yang dipercaya masyarakat Indonesia melalui '
              'pelayanan profesional, transparan, dan inovatif.',
              style: textTheme.bodyMedium,
            ),

            const SizedBox(height: 20),

            /// ==========================
            /// MISI
            /// ==========================
            Text(
              'Misi',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            _bullet(
              context,
              'Memberikan layanan servis handphone yang cepat, aman, dan berkualitas.',
            ),
            _bullet(
              context,
              'Menyediakan marketplace HP second dengan kondisi jelas dan harga transparan.',
            ),
            _bullet(
              context,
              'Menghadirkan pengalaman pengguna yang mudah dan nyaman melalui aplikasi Boicell.',
            ),
            _bullet(
              context,
              'Mengutamakan kepuasan dan kepercayaan pelanggan.',
            ),

            const SizedBox(height: 20),

            /// ==========================
            /// KEUNGGULAN
            /// ==========================
            Text(
              'Keunggulan Boicell',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            _bullet(
              context,
              'Teknisi berpengalaman dan profesional.',
            ),
            _bullet(
              context,
              'Garansi servis hingga 90 hari.',
            ),
            _bullet(
              context,
              'Monitoring status perbaikan secara real-time.',
            ),
            _bullet(
              context,
              'Pilihan HP second berkualitas dengan grade yang jelas.',
            ),

            const SizedBox(height: 20),

            /// ==========================
            /// PENUTUP
            /// ==========================
            Text(
              'Komitmen Kami',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Boicell berkomitmen untuk terus berkembang dan '
              'berinovasi demi memberikan layanan terbaik. '
              'Kami percaya bahwa teknologi harus memudahkan '
              'kehidupan, bukan mempersulit. Terima kasih telah '
              'mempercayakan kebutuhan handphone Anda kepada Boicell.',
              style: textTheme.bodyMedium,
            ),

            const SizedBox(height: 32),

            /// ==========================
            /// FOOTER
            /// ==========================
            Center(
              child: Text(
                '© 2025 Boicell. All rights reserved.',
                style: textTheme.bodySmall?.copyWith(
                  color:
                      colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ==========================
  /// BULLET TEXT
  /// ==========================
  Widget _bullet(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('•  '),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
