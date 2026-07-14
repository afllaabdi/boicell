import 'package:boicell/app/customer/chat_teknisi/chat_teknisi_view.dart';
import 'package:boicell/app/customer/checkout/bindings/checkout_binding.dart';
import 'package:boicell/app/customer/checkout/views/checkout_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../models/product_model.dart';
import '../../../data/controllers/favorite_controller.dart';

class ProductDetailView extends StatelessWidget {
  final Product product;

  const ProductDetailView({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;

    final favoriteController = Get.find<FavoriteController>();

    /// 🔥 FIX UTAMA (INT → STRING)
    final String productId = product.id.toString();

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          /// ==========================
          /// IMAGE HEADER + FAVORITE
          /// ==========================
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: colorScheme.primary,
            actions: [
              Obx(() {
                final isFavorite =
                    favoriteController.isFavorite(productId);

                return IconButton(
                  icon: Icon(
                    isFavorite
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: isFavorite
                        ? Colors.red
                        : colorScheme.onPrimary,
                  ),
                  onPressed: () async {
                    await favoriteController.toggleFavorite(
                      productId,
                    );

                    Get.snackbar(
                      'Favorit',
                      isFavorite
                          ? 'Dihapus dari favorit'
                          : 'Ditambahkan ke favorit',
                      snackPosition: SnackPosition.BOTTOM,
                      duration: const Duration(seconds: 1),
                    );
                  },
                );
              }),
            ],
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                product.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onPrimary,
                ),
              ),
              background: Image.network(
                product.thumbnail,
                fit: BoxFit.cover,
              ),
            ),
          ),

          /// ==========================
          /// CONTENT
          /// ==========================
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// PRICE
                  Text(
                    'Rp ${product.price.toStringAsFixed(0)}',
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.primary,
                    ),
                  ),

                  const SizedBox(height: 6),

                  /// BRAND
                  Text(
                    product.brand,
                    style: textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface
                          .withValues(alpha: 0.6),
                    ),
                  ),

                  const SizedBox(height: 24),

                  /// SPESIFIKASI
                  Text(
                    'Spesifikasi',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  _SpecItem(
                    label: 'Deskripsi',
                    value: product.description,
                  ),

                  const SizedBox(height: 24),

                  /// KONDISI SECOND
                  Text(
                    'Kondisi HP (Second)',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const _ConditionItem(
                    title: 'Grade',
                    value: 'A (Sangat Baik)',
                  ),
                  const _ConditionItem(
                    title: 'Kondisi Fisik',
                    value: '90% mulus, lecet tipis',
                  ),
                  const _ConditionItem(
                    title: 'Fungsi',
                    value:
                        'Normal (kamera, speaker, touchscreen)',
                  ),
                  const _ConditionItem(
                    title: 'Garansi',
                    value: '7 hari tukar unit',
                  ),

                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),

      /// ==========================
      /// BOTTOM ACTION
      /// ==========================
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(
                alpha: isDark ? 0.4 : 0.12,
              ),
              blurRadius: 6,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          children: [
            /// CHAT
            Expanded(
              child: OutlinedButton.icon(
                icon: Icon(
                  Icons.chat_bubble_outline,
                  color: colorScheme.primary,
                ),
                label: Text(
                  'Chat Teknisi',
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(
                    color: colorScheme.primary,
                    width: 1.5,
                  ),
                  padding:
                      const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  Get.to(
                    () => const ChatTeknisiView(),
                    transition: Transition.rightToLeft,
                  );
                },
              ),
            ),

            const SizedBox(width: 12),

            /// BUY
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: colorScheme.primary,
                  foregroundColor: colorScheme.onPrimary,
                  padding:
                      const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  Get.to(
                    () => const CheckoutView(),
                    binding: CheckoutBinding(),
                    arguments: product,
                    transition: Transition.rightToLeft,
                  );
                },
                child: const Text(
                  'Beli',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ==========================
/// SPEC ITEM
/// ==========================
class _SpecItem extends StatelessWidget {
  final String label;
  final String value;

  const _SpecItem({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(
                    color:
                        cs.onSurface.withValues(alpha: 0.6),
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

/// ==========================
/// CONDITION ITEM
/// ==========================
class _ConditionItem extends StatelessWidget {
  final String title;
  final String value;

  const _ConditionItem({
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: isDark ? 0.3 : 0.08,
            ),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            Icons.check_circle,
            size: 20,
            color: cs.primary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: cs.onSurface,
                ),
                children: [
                  TextSpan(
                    text: '$title: ',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextSpan(text: value),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
