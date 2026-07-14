import 'package:boicell/app/data/services/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

class ReservationBottomSheet extends StatefulWidget {
  const ReservationBottomSheet({super.key});

  @override
  State<ReservationBottomSheet> createState() =>
      _ReservationBottomSheetState();
}

class _ReservationBottomSheetState
    extends State<ReservationBottomSheet> {
  final SupabaseClient supabase = Supabase.instance.client;

  DateTime? selectedDate;
  String? selectedTime;

  bool isLoadingTimes = false;

  /// Jam operasional
  final List<String> availableTimes = [
    '09:00',
    '10:00',
    '11:00',
    '12:00',
    '13:00',
    '14:00',
    '15:00',
    '16:00',
    '17:00',
    '18:00',
    '19:00',
    '20:00',
  ];

  /// Jam yang sudah dibooking
  Set<String> bookedTimes = {};

  /// ============================
  /// AMBIL JAM TERPAKAI
  /// ============================
  Future<void> fetchBookedTimes(DateTime date) async {
    setState(() {
      isLoadingTimes = true;
      bookedTimes.clear();
    });

    try {
      final response = await supabase
          .from('reservations')
          .select('service_time')
          .eq(
            'service_date',
            DateFormat('yyyy-MM-dd').format(date),
          );

      bookedTimes = response
          .map<String>((e) {
            final time = e['service_time'];
            if (time == null) return '';
            return time.toString().substring(0, 5);
          })
          .where((t) => t.isNotEmpty)
          .toSet();
    } catch (e) {
      Get.snackbar(
        'Error',
        'Gagal mengambil jadwal',
        snackPosition: SnackPosition.BOTTOM,
      );
    } finally {
      if (mounted) {
        setState(() => isLoadingTimes = false);
      }
    }
  }

  /// ============================
  /// SIMPAN RESERVASI
  /// ============================
  Future<void> saveReservation() async {
    if (selectedDate == null || selectedTime == null) {
      Get.snackbar(
        'Peringatan',
        'Pilih tanggal dan jam terlebih dahulu',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final user = supabase.auth.currentUser;
    if (user == null) {
      Get.snackbar(
        'Error',
        'Silakan login terlebih dahulu',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      await supabase.from('reservations').insert({
        'user_id': user.id,
        'service_date':
            DateFormat('yyyy-MM-dd').format(selectedDate!),
        'service_time': selectedTime,
        'status': 'pending',
      });

      final formattedDate =
          DateFormat('dd MMM yyyy').format(selectedDate!);

      /// 🔔 PUSH NOTIFICATION (AMAN)
      await NotificationService.showReservationSuccess(
        date: formattedDate,
        time: selectedTime ?? '',
      );

      Get.snackbar(
        'Berhasil',
        'Reservasi berhasil dibuat',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      Get.snackbar(
        'Gagal',
        'Jam ini baru saja dipesan user lain',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// ============================
  /// UI
  /// ============================
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Reservasi Servis',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 16),

          CalendarDatePicker(
            initialDate: DateTime.now(),
            firstDate: DateTime.now(),
            lastDate:
                DateTime.now().add(const Duration(days: 30)),
            onDateChanged: (date) {
              setState(() {
                selectedDate = date;
                selectedTime = null;
              });
              fetchBookedTimes(date);
            },
          ),

          const SizedBox(height: 16),

          if (isLoadingTimes)
            const Center(child: CircularProgressIndicator()),

          if (!isLoadingTimes && selectedDate != null)
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: availableTimes.length,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 2.2,
              ),
              itemBuilder: (context, index) {
                final time = availableTimes[index];
                final isBooked = bookedTimes.contains(time);
                final isSelected = selectedTime == time;

                return InkWell(
                  onTap: isBooked
                      ? null
                      : () {
                          setState(() {
                            selectedTime = time;
                          });
                        },
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isBooked
                          ? Colors.grey.shade300
                          : isSelected
                              ? cs.primary
                              : cs.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color:
                            isBooked ? Colors.grey : cs.primary,
                      ),
                    ),
                    child: Text(
                      time,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: isBooked
                            ? Colors.grey
                            : isSelected
                                ? cs.onPrimary
                                : cs.onSurface,
                      ),
                    ),
                  ),
                );
              },
            ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: saveReservation,
              child: const Text('Konfirmasi Reservasi'),
            ),
          ),
        ],
      ),
    );
  }
}
