import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

class AdminDashboardView extends StatefulWidget {
  const AdminDashboardView({super.key});

  @override
  State<AdminDashboardView> createState() => _AdminDashboardViewState();
}

class _AdminDashboardViewState extends State<AdminDashboardView> {
  final supabase = Supabase.instance.client;

  int todayReservation = 0;
  int pendingReservation = 0;
  int runningOrder = 0;

  Map<String, int> weeklyStats = {};
  List<Map<String, dynamic>> upcomingReservations = [];

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  /// ==========================
  /// LOAD DASHBOARD DATA
  /// ==========================
  Future<void> _loadDashboard() async {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

    /// 1️⃣ Reservasi hari ini
    final todayData = await supabase
        .from('reservations')
        .select('id')
        .eq('service_date', today);

    /// 2️⃣ Pending reservasi
    final pendingData = await supabase
        .from('reservations')
        .select('id')
        .eq('status', 'pending');

    /// 3️⃣ Order berjalan
    final orderData = await supabase
        .from('orders')
        .select('id')
        .neq('status', 'completed');

    /// 4️⃣ Statistik 7 hari terakhir
    final last7Days = DateTime.now().subtract(const Duration(days: 6));

    final weeklyData = await supabase
        .from('reservations')
        .select('service_date')
        .gte(
          'service_date',
          DateFormat('yyyy-MM-dd').format(last7Days),
        );

    /// Grouping manual
    Map<String, int> temp = {};
    for (var item in weeklyData) {
      final date = item['service_date'];
      temp[date] = (temp[date] ?? 0) + 1;
    }

    /// 5️⃣ Reservasi terdekat → terjauh
    final upcoming = await supabase
        .from('reservations')
        .select('''
          service_date,
          service_time,
          status,
          profiles:profiles (
            name
          )
        ''')
        .gte(
          'service_date',
          DateFormat('yyyy-MM-dd').format(DateTime.now()),
        )
        .order('service_date', ascending: true)
        .order('service_time', ascending: true)
        .limit(5);

    setState(() {
      todayReservation = todayData.length;
      pendingReservation = pendingData.length;
      runningOrder = orderData.length;
      weeklyStats = temp;
      upcomingReservations =
          List<Map<String, dynamic>>.from(upcoming);
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// HEADER
          Text(
            'Dashboard',
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            'Ringkasan operasional hari ini',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: cs.onSurface.withValues(alpha: 0.6),
                ),
          ),

          const SizedBox(height: 24),

          /// STAT ROW
          Row(
            children: [
              Expanded(
                child: _MiniStat(
                  label: 'Hari Ini',
                  value: todayReservation.toString(),
                  accent: cs.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MiniStat(
                  label: 'Pending',
                  value: pendingReservation.toString(),
                  accent: Colors.red,
                  highlight: pendingReservation > 0,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MiniStat(
                  label: 'Order',
                  value: runningOrder.toString(),
                  accent: Colors.green,
                ),
              ),
            ],
          ),

          const SizedBox(height: 32),

          /// CHART
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Aktivitas Servis',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              Text(
                '7 hari terakhir',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: cs.primary),
              ),
            ],
          ),

          const SizedBox(height: 12),

          _WeeklyChart(data: weeklyStats),

          const SizedBox(height: 36),

          /// UPCOMING RESERVATIONS
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Reservasi Terdekat',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              Text(
                'hingga terjauh',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(
                      color: cs.onSurface.withValues(alpha: 0.6),
                    ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          upcomingReservations.isEmpty
              ? Text(
                  'Belum ada reservasi',
                  style: Theme.of(context).textTheme.bodySmall,
                )
              : Column(
                  children: upcomingReservations
                      .map(
                        (item) => _UpcomingReservationTile(
                          date: item['service_date'],
                          time: item['service_time'],
                          name:
                              item['profiles']?['name'] ?? 'User',
                          status: item['status'],
                        ),
                      )
                      .toList(),
                ),
        ],
      ),
    );
  }
}


class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final Color accent;
  final bool highlight;

  const _MiniStat({
    required this.label,
    required this.value,
    required this.accent,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: highlight
              ? accent.withValues(alpha: 0.5)
              : cs.outline.withValues(alpha: 0.12),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(
                  color: cs.onSurface.withValues(alpha: 0.6),
                ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: accent,
                ),
          ),
        ],
      ),
    );
  }
}


//////////////////////////////////////////////////
/// BEAUTIFIED WEEKLY BAR CHART
//////////////////////////////////////////////////
class _WeeklyChart extends StatelessWidget {
  final Map<String, int> data;

  const _WeeklyChart({required this.data});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    /// Generate 7 hari terakhir (fix order)
    final today = DateTime.now();
    final days = List.generate(7, (i) {
      final date = today.subtract(Duration(days: 6 - i));
      final key = DateFormat('yyyy-MM-dd').format(date);
      return {'date': date, 'key': key, 'value': data[key] ?? 0};
    });

    final maxValue = days
        .map((e) => e['value'] as int)
        .reduce((a, b) => a > b ? a : b)
        .clamp(1, 999);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cs.outline.withValues(alpha: 0.15)),
        boxShadow: [
          BoxShadow(
            color: cs.shadow.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// TITLE
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Jumlah Servis',
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              Text(
                '7 Hari Terakhir',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: cs.primary),
              ),
            ],
          ),

          const SizedBox(height: 20),

          /// CHART
          SizedBox(
            height: 180,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: days.map((item) {
                final value = item['value'] as int;
                final date = item['date'] as DateTime;
                final isToday =
                    DateFormat('yyyy-MM-dd').format(date) ==
                    DateFormat('yyyy-MM-dd').format(today);

                final barHeight = (value / maxValue) * 110 + 6;

                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      /// VALUE LABEL
                      Text(
                        value.toString(),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: value == 0
                              ? cs.onSurface.withValues(alpha: 0.3)
                              : cs.onSurface,
                        ),
                      ),
                      const SizedBox(height: 6),

                      /// BAR
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 500),
                        height: barHeight,
                        margin: const EdgeInsets.symmetric(horizontal: 6),
                        decoration: BoxDecoration(
                          gradient: isToday
                              ? LinearGradient(
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                  colors: [
                                    cs.primary,
                                    cs.primary.withValues(alpha: 0.6),
                                  ],
                                )
                              : null,
                          color: isToday
                              ? null
                              : cs.primary.withValues(alpha: 0.25),
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),

                      const SizedBox(height: 8),

                      /// DAY LABEL
                      Text(
                        DateFormat('E').format(date),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: isToday
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: isToday
                              ? cs.primary
                              : cs.onSurface.withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _UpcomingReservationTile extends StatelessWidget {
  final String date;
  final String time;
  final String name;
  final String status;

  const _UpcomingReservationTile({
    required this.date,
    required this.time,
    required this.name,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    Color statusColor;
    switch (status) {
      case 'pending':
        statusColor = Colors.orange;
        break;
      case 'confirmed':
        statusColor = cs.primary;
        break;
      case 'completed':
        statusColor = Colors.green;
        break;
      default:
        statusColor = cs.onSurface.withValues(alpha: 0.5);
    }

    final formattedDate =
        DateFormat('dd MMM').format(DateTime.parse(date));

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: cs.outline.withValues(alpha: 0.12),
          ),
        ),
      ),
      child: Row(
        children: [
          /// TIME
          SizedBox(
            width: 70,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  time.substring(0, 5),
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                Text(
                  formattedDate,
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(
                        color:
                            cs.onSurface.withValues(alpha: 0.6),
                      ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          /// NAME
          Expanded(
            child: Text(
              name,
              style: Theme.of(context).textTheme.bodyMedium,
              overflow: TextOverflow.ellipsis,
            ),
          ),

          /// STATUS DOT
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: statusColor,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}


