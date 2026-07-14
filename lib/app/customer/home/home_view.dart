import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../location/views/location_view.dart';
import '../about/about_boicell_view.dart';
import '../reservation/views/reservation_bottom_sheet.dart';
import '../forum/views/forum_view.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          PromoBanner(),
          SizedBox(height: 24),
          _HomeTitle(),
          SizedBox(height: 12),
          FeatureGrid(),
        ],
      ),
    );
  }
}

//////////////////////////////////////////////////
/// TITLE
//////////////////////////////////////////////////
class _HomeTitle extends StatelessWidget {
  const _HomeTitle();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Text(
      'Layanan Utama',
      style: textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

//////////////////////////////////////////////////
/// PROMO BANNER
//////////////////////////////////////////////////
class PromoBanner extends StatelessWidget {
  const PromoBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          image: const DecorationImage(
            image: AssetImage('assets/images/dummy_banner.jpg'),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.black.withOpacity(
              isDark ? 0.55 : 0.35,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.amber,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  'Promo Flash Sale',
                  style: Theme.of(context)
                      .textTheme
                      .labelSmall
                      ?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                ),
              ),
              const Spacer(),
              Text(
                'Diskon 30% Servis LCD\nBerlaku hingga akhir bulan',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      height: 1.3,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

//////////////////////////////////////////////////
/// FEATURE GRID
//////////////////////////////////////////////////
class FeatureGrid extends StatelessWidget {
  const FeatureGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.1,
      children: const [
        FeatureCard(
          icon: Icons.calendar_month,
          title: 'Reservasi',
          subtitle: 'Pilih tanggal & waktu',
          accentColor: Color(0xFFBFECFF),
          navigateToReservation: true,
        ),
        FeatureCard(
          icon: Icons.location_on,
          title: 'Lokasi Boicell',
          subtitle: 'Cari cabang terdekat',
          accentColor: Color(0xFFA9FFA1),
          navigateToLocation: true,
        ),
        FeatureCard(
          icon: Icons.forum,
          title: 'Forum Diskusi',
          subtitle: 'Tanya & berbagi',
          accentColor: Color(0xFFE7BFFF),
          navigateToForum: true,
        ),
        FeatureCard(
          icon: Icons.info_outline,
          title: 'About Boicell',
          subtitle: 'Tentang aplikasi',
          accentColor: Color(0xFFFFBFC0),
          navigateToAbout: true,
        ),
      ],
    );
  }
}

//////////////////////////////////////////////////
/// FEATURE CARD
//////////////////////////////////////////////////
class FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color accentColor;
  final bool navigateToLocation;
  final bool navigateToAbout;
  final bool navigateToReservation;
  final bool navigateToForum;

  const FeatureCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accentColor,
    this.navigateToLocation = false,
    this.navigateToAbout = false,
    this.navigateToReservation = false,
    this.navigateToForum = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        if (navigateToReservation) {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            builder: (_) => const ReservationBottomSheet(),
          );
        } else if (navigateToLocation) {
          Get.to(() => const LocationView());
        } else if (navigateToForum) {
          Get.to(() => const ForumView());
        } else if (navigateToAbout) {
          Get.to(() => const AboutBoicellView());
        } else {
          Get.snackbar(
            title,
            'Fitur belum tersedia',
            snackPosition: SnackPosition.BOTTOM,
          );
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(
                isDark ? 0.35 : 0.1,
              ),
              blurRadius: 6,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: accentColor.withOpacity(
                  isDark ? 0.25 : 1,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                size: 28,
                color: isDark
                    ? cs.onSurface.withOpacity(0.85)
                    : cs.primary,
              ),
            ),
            const Spacer(),
            Text(
              title,
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: textTheme.bodySmall?.copyWith(
                color: cs.onSurface.withOpacity(0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
