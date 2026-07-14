import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/branch_model.dart';
import '../services/location_service.dart';

class LocationView extends StatefulWidget {
  const LocationView({super.key});

  @override
  State<LocationView> createState() => _LocationViewState();
}

class _LocationViewState extends State<LocationView> {
  final MapController _mapController = MapController();

  LatLng? userLatLng;
  bool isLoading = true;
  String? error;
  StreamSubscription<Position>? _stream;

  final List<Branch> branches = [
    Branch(
      id: '1',
      name: 'Boicell Soekarno Hatta',
      address: 'Jl. Soekarno Hatta No.12',
      latitude: -7.946527,
      longitude: 112.615589,
    ),
    Branch(
      id: '2',
      name: 'Boicell Dinoyo',
      address: 'Jl. MT Haryono No.25',
      latitude: -7.951987,
      longitude: 112.612345,
    ),
    Branch(
      id: '3',
      name: 'Boicell Blimbing',
      address: 'Jl. Ahmad Yani No.88',
      latitude: -7.939123,
      longitude: 112.642111,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadLocation();
  }

  Future<void> _loadLocation() async {
    try {
      final pos = await LocationService.getCurrentLocation();

      setState(() {
        userLatLng = LatLng(pos.latitude, pos.longitude);
        isLoading = false;
      });

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (userLatLng != null) {
          _mapController.move(userLatLng!, 15);
        }
      });

      _stream = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 10,
        ),
      ).listen((pos) {
        setState(() {
          userLatLng = LatLng(pos.latitude, pos.longitude);
        });
      });
    } catch (e) {
      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _stream?.cancel();
    super.dispose();
  }

  void _centerToUser() {
    if (userLatLng != null) {
      _mapController.move(userLatLng!, 17);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lokasi Boicell Terdekat'),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(child: Text(error!))
              : Stack(
                  children: [
                    /// ==========================
                    /// MAP
                    /// ==========================
                    FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: userLatLng!,
                        initialZoom: 15,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.boicell.app',
                        ),

                        /// USER MARKER
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: userLatLng!,
                              width: 70,
                              height: 70,
                              child: Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.blue.withOpacity(0.2),
                                ),
                                child: const Center(
                                  child: Icon(
                                    Icons.my_location,
                                    color: Colors.blue,
                                    size: 32,
                                  ),
                                ),
                              ),
                            ),
                            ...branches.map(
                              (b) => Marker(
                                point: LatLng(b.latitude, b.longitude),
                                width: 50,
                                height: 50,
                                child: const Icon(
                                  Icons.store,
                                  color: Colors.red,
                                  size: 32,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    /// ==========================
                    /// BUTTON: CURRENT LOCATION
                    /// ==========================
                    Positioned(
                      right: 16,
                      bottom: 140,
                      child: FloatingActionButton(
                        heroTag: 'center_location',
                        backgroundColor: theme.colorScheme.primary,
                        onPressed: _centerToUser,
                        child: const Icon(
                          Icons.my_location,
                          color: Colors.white,
                        ),
                      ),
                    ),

                    /// ==========================
                    /// DRAGGABLE LIST
                    /// ==========================
                    DraggableScrollableSheet(
                      initialChildSize: 0.35,
                      minChildSize: 0.2,
                      maxChildSize: 0.75,
                      builder: (context, scrollController) {
                        return Container(
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surface,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(24),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.15),
                                blurRadius: 12,
                                offset: const Offset(0, -4),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              const SizedBox(height: 12),
                              Container(
                                width: 48,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: theme.dividerColor,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Expanded(
                                child: ListView.builder(
                                  controller: scrollController,
                                  padding: const EdgeInsets.all(16),
                                  itemCount: branches.length,
                                  itemBuilder: (context, index) {
                                    final b = branches[index];
                                    final distance =
                                        LocationService.calculateDistance(
                                      userLatLng!.latitude,
                                      userLatLng!.longitude,
                                      b.latitude,
                                      b.longitude,
                                    );

                                    return _BranchCard(
                                      branch: b,
                                      distance: distance,
                                      onTapMap: () {
                                        _mapController.move(
                                          LatLng(b.latitude, b.longitude),
                                          17,
                                        );
                                      },
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
    );
  }
}

class _BranchCard extends StatelessWidget {
  final Branch branch;
  final double distance;
  final VoidCallback onTapMap;

  const _BranchCard({
    required this.branch,
    required this.distance,
    required this.onTapMap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              branch.name,
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              branch.address,
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.place, size: 16, color: Colors.red),
                const SizedBox(width: 6),
                Text(
                  '${distance.toStringAsFixed(2)} km dari lokasi Anda',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: onTapMap,
                  child: const Text('Fokuskan'),
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.map),
                  label: const Text('Buka Maps'),
                  onPressed: () async {
                    final url =
                        'https://www.google.com/maps/search/?api=1&query=${branch.latitude},${branch.longitude}';
                    await launchUrl(Uri.parse(url));
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
