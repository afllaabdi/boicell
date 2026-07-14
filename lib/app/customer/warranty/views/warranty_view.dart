import 'package:flutter/material.dart';

class WarrantyView extends StatelessWidget {
  const WarrantyView({super.key});

  /// ==========================
  /// DUMMY DATA GARANSI
  /// ==========================
  List<Map<String, dynamic>> get warranties => [
        {
          'title': 'iPhone 11 128GB',
          'type': 'Produk',
          'endDate': DateTime.now().add(const Duration(days: 30)),
        },
        {
          'title': 'Servis Ganti LCD',
          'type': 'Servis',
          'endDate': DateTime.now().add(const Duration(days: 14)),
        },
        {
          'title': 'Servis Baterai',
          'type': 'Servis',
          'endDate': DateTime.now().subtract(const Duration(days: 5)),
        },
      ];

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text('Garansi Saya'),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: warranties.length,
        itemBuilder: (context, index) {
          final item = warranties[index];
          final DateTime endDate = item['endDate'];
          final bool isActive = endDate.isAfter(DateTime.now());

          return _WarrantyCard(
            title: item['title'],
            type: item['type'],
            endDate: endDate,
            isActive: isActive,
          );
        },
      ),
    );
  }
}

/// ==========================
/// WARRANTY CARD
/// ==========================
class _WarrantyCard extends StatelessWidget {
  final String title;
  final String type;
  final DateTime endDate;
  final bool isActive;

  const _WarrantyCard({
    required this.title,
    required this.type,
    required this.endDate,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isActive
              ? cs.primary.withValues(alpha: 0.4)
              : cs.outline.withValues(alpha: 0.3),
        ),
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
          /// TITLE
          Text(
            title,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 4),

          /// TYPE
          Text(
            type,
            style: theme.textTheme.bodySmall?.copyWith(
              color: cs.onSurface.withValues(alpha: 0.6),
            ),
          ),

          const SizedBox(height: 12),

          /// DATE
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Berlaku hingga',
                style: theme.textTheme.bodySmall,
              ),
              Text(
                '${endDate.day}/${endDate.month}/${endDate.year}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          /// STATUS BADGE
          Align(
            alignment: Alignment.centerRight,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: isActive
                    ? Colors.green.withValues(alpha: 0.15)
                    : Colors.red.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                isActive ? 'Garansi Aktif' : 'Garansi Habis',
                style: TextStyle(
                  color: isActive ? Colors.green : Colors.red,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
