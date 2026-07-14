import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../location/services/location_service.dart';
import '../services/customer_location_service.dart';

class CustomerLocationView extends StatefulWidget {
  const CustomerLocationView({super.key});

  @override
  State<CustomerLocationView> createState() =>
      _CustomerLocationViewState();
}

class _CustomerLocationViewState extends State<CustomerLocationView> {
  double? lat;
  double? lng;
  String? address;
  bool isLoading = false;

  Future<void> _saveLocation() async {
    try {
      setState(() => isLoading = true);

      final pos = await LocationService.getCurrentLocation();
      lat = pos.latitude;
      lng = pos.longitude;

      address = 'Lat: ${lat!.toStringAsFixed(5)}, '
          'Lng: ${lng!.toStringAsFixed(5)}';

      await CustomerLocationService.saveLocation(
        latitude: lat!,
        longitude: lng!,
        address: address!,
      );

      Get.snackbar(
        'Berhasil',
        'Lokasi berhasil disimpan',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        e.toString(),
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Alamat Customer'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            /// INFO
            Container(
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
                  Text(
                    'Lokasi Anda',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    address ?? 'Belum ada lokasi tersimpan',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),

            const Spacer(),

            /// BUTTON
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.my_location),
                label: Text(
                  isLoading
                      ? 'Menyimpan...'
                      : 'Simpan Lokasi Otomatis',
                ),
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: isLoading ? null : _saveLocation,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
