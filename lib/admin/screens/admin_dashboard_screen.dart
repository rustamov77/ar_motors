import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/car.dart';
import '../../models/inquiry.dart';
import '../../services/firestore_service.dart';
import '../../widgets/app_theme.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final fs = FirestoreService();

    return StreamBuilder<List<Car>>(
      stream: fs.carsStream(),
      builder: (context, carSnap) {
        return StreamBuilder<List<Inquiry>>(
          stream: fs.allInquiriesStream(),
          builder: (context, inqSnap) {
            final cars = carSnap.data ?? [];
            final inquiries = inqSnap.data ?? [];
            final newCars = cars.where((c) => c.isNew).length;
            final newInquiries =
                inquiries.where((i) => i.status == 'New').length;
            final inProgress =
                inquiries.where((i) => i.status == 'In Progress').length;

            final loading =
                carSnap.connectionState == ConnectionState.waiting ||
                    inqSnap.connectionState == ConnectionState.waiting;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Обзор',
                    style: GoogleFonts.nunito(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Сводка по автомобилям и заявкам',
                    style: GoogleFonts.nunito(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.5),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (loading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(40),
                        child: CircularProgressIndicator(color: AppTheme.accent),
                      ),
                    )
                  else
                    LayoutBuilder(builder: (context, constraints) {
                      final cols = constraints.maxWidth >= 1100
                          ? 4
                          : constraints.maxWidth >= 700
                              ? 2
                              : 1;
                      final cards = [
                        _StatCard(
                          icon: Icons.directions_car_rounded,
                          label: 'Всего автомобилей',
                          value: '${cars.length}',
                          color: AppTheme.accent,
                        ),
                        _StatCard(
                          icon: Icons.fiber_new_rounded,
                          label: 'Новых автомобилей',
                          value: '$newCars',
                          color: AppTheme.success,
                        ),
                        _StatCard(
                          icon: Icons.mail_outline_rounded,
                          label: 'Всего заявок',
                          value: '${inquiries.length}',
                          color: AppTheme.accent,
                        ),
                        _StatCard(
                          icon: Icons.notifications_active_outlined,
                          label: 'Новые заявки',
                          value: '$newInquiries',
                          color: AppTheme.error,
                        ),
                        _StatCard(
                          icon: Icons.timelapse_rounded,
                          label: 'В работе',
                          value: '$inProgress',
                          color: Colors.orange,
                        ),
                      ];
                      return GridView.count(
                        crossAxisCount: cols,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                        childAspectRatio: 2.2,
                        children: cards,
                      );
                    }),
                  if (!loading) ...[
                    const SizedBox(height: 32),
                    _WeeklyInquiriesCard(inquiries: inquiries),
                  ],
                  const SizedBox(height: 32),
                  Text(
                    'Последние заявки',
                    style: GoogleFonts.nunito(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (!loading && inquiries.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        'Заявок пока нет',
                        style: GoogleFonts.nunito(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.4),
                        ),
                      ),
                    )
                  else
                    ...inquiries.take(5).map((inq) => _RecentInquiryTile(inquiry: inq)),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  value,
                  style: GoogleFonts.nunito(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  label,
                  style: GoogleFonts.nunito(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.5),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyInquiriesCard extends StatelessWidget {
  final List<Inquiry> inquiries;
  const _WeeklyInquiriesCard({required this.inquiries});

  static const _weekdays = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final days = List.generate(7, (i) => today.subtract(Duration(days: 6 - i)));
    final counts = List<int>.filled(7, 0);
    for (final inq in inquiries) {
      final d = DateTime(
          inq.createdAt.year, inq.createdAt.month, inq.createdAt.day);
      for (var i = 0; i < 7; i++) {
        if (d == days[i]) {
          counts[i]++;
          break;
        }
      }
    }
    final maxCount = counts.fold<int>(0, (m, c) => c > m ? c : m);
    final maxY = (maxCount == 0 ? 1 : maxCount).toDouble() * 1.25 + 0.4;
    final total = counts.fold<int>(0, (a, b) => a + b);
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Заявки за неделю',
                style: GoogleFonts.nunito(
                  color: onSurface,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                '$total всего',
                style: GoogleFonts.nunito(
                  color: AppTheme.accent,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 180,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: maxY,
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => AppTheme.accentDark,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                        BarTooltipItem(
                      '${rod.toY.toInt()}',
                      GoogleFonts.nunito(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      getTitlesWidget: (value, meta) {
                        final i = value.toInt();
                        if (i < 0 || i >= 7) return const SizedBox.shrink();
                        final d = days[i];
                        return SideTitleWidget(
                          meta: meta,
                          child: Text(
                            _weekdays[d.weekday - 1],
                            style: GoogleFonts.nunito(
                              color: onSurface.withValues(alpha: 0.5),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barGroups: [
                  for (var i = 0; i < 7; i++)
                    BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: counts[i].toDouble(),
                          width: 18,
                          borderRadius: BorderRadius.circular(6),
                          gradient: const LinearGradient(
                            colors: [AppTheme.accent, AppTheme.accentDark],
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentInquiryTile extends StatelessWidget {
  final Inquiry inquiry;
  const _RecentInquiryTile({required this.inquiry});

  Color _statusColor(String s) {
    switch (s) {
      case 'In Progress':
        return Colors.orange;
      case 'Completed':
        return AppTheme.success;
      case 'Rejected':
        return AppTheme.error;
      default:
        return AppTheme.accent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(inquiry.status);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  inquiry.carName.isEmpty ? 'Общий запрос' : inquiry.carName,
                  style: GoogleFonts.nunito(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.5,
                  ),
                ),
                Text(
                  '${inquiry.name} • ${inquiry.phone}',
                  style: GoogleFonts.nunito(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.5),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: color.withValues(alpha: 0.4)),
            ),
            child: Text(
              inquiry.status,
              style: GoogleFonts.nunito(
                  color: color, fontSize: 11, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
