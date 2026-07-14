import 'package:boicell/app/customer/chat_teknisi/chat_teknisi_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/controllers/favorite_controller.dart';
import '../../customer/marketplace/views/favorite_view.dart';

class StickyTopBar extends StatelessWidget
    implements PreferredSizeWidget {
  final String title;
  final bool showActions;

  const StickyTopBar({
    super.key,
    required this.title,
    this.showActions = true,
  });

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final favoriteController = Get.find<FavoriteController>();

    /// ==========================
    /// WARNA DINAMIS
    /// ==========================
    final bgColor = isDark ? cs.surface : cs.primary;
    final fgColor = isDark ? cs.onSurface : cs.onPrimary;

    return AppBar(
      backgroundColor: bgColor,
      elevation: isDark ? 0 : 1,

      /// ==========================
      /// TITLE (LOGO + TEXT)
      /// ==========================
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            'assets/images/logo_boicell.png',
            width: 28,
            height: 28,
            fit: BoxFit.contain,
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              color: fgColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),

      actions: showActions
          ? [
              /// ==========================
              /// FAVORITE + BADGE
              /// ==========================
              Obx(() {
                final count =
                    favoriteController.favorites.length;

                return Stack(
                  alignment: Alignment.center,
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.favorite,
                        color: fgColor,
                      ),
                      onPressed: () {
                        Get.to(
                          () => const FavoriteView(),
                          transition: Transition.rightToLeft,
                        );
                      },
                    ),
                    if (count > 0)
                      Positioned(
                        top: 10,
                        right: 10,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 18,
                            minHeight: 18,
                          ),
                          child: Text(
                            count.toString(),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              }),

              /// ==========================
              /// CHAT TEKNISI
              /// ==========================
              IconButton(
                icon: Icon(
                  Icons.chat_bubble_outline,
                  color: fgColor,
                ),
                onPressed: () {
                  Get.to(
                    () => const ChatTeknisiView(),
                    transition: Transition.rightToLeft,
                  );
                },
              ),

              const SizedBox(width: 8),
            ]
          : [],
    );
  }
}
