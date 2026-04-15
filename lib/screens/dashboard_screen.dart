import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../providers.dart';
import '../models/medication.dart';
import '../theme.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final meds = ref.watch(medsProvider);
    final metrics = ref.watch(healthMetricsProvider);
    final symptoms = ref.watch(symptomsProvider);
    final water = ref.watch(waterIntakeProvider);
    final taken = meds.where((m) => m.taken).length;
    final rate = meds.isEmpty ? 0.0 : taken / meds.length;
    final bestStreak = meds.isEmpty ? 0 : meds.map((m) => m.currentStreak).reduce((a, b) => a > b ? a : b);
    final waterPct = (water / 2500).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(title: const Text('Dashboard'), backgroundColor: AppTheme.card,
        actions: [
          IconButton(icon: const Icon(Icons.picture_as_pdf_outlined, size: 22), onPressed: () => context.push('/report')),
          IconButton(icon: const Icon(Icons.people_alt_outlined, size: 22), onPressed: () => context.push('/caregiver')),
        ]),
      body: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 100), child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, children: [

          // Summary row with 3 mini circles
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: AppTheme.card, borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.divider)),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
              _CircleStat(percent: rate, label: 'Adherence',
                color: rate >= 0.8 ? AppTheme.primary : rate >= 0.5 ? AppTheme.warning : AppTheme.error,
                centerText: '${(rate * 100).toStringAsFixed(0)}%'),
              _CircleStat(percent: waterPct, label: 'Water', color: AppTheme.water,
                centerText: '${water}ml'),
              _CircleStat(percent: bestStreak > 0 ? (bestStreak / 30).clamp(0, 1) : 0,
                label: 'Streak', color: Colors.orange,
                centerText: '${bestStreak}d'),
            ])),
          const SizedBox(height: 20),

          // Streak badge
          if (bestStreak >= 7) ...[
            _StreakBadge(streak: bestStreak),
            const SizedBox(height: 20),
          ],

          // Weekly chart
          const Text('Weekly adherence', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.fromLTRB(8, 20, 16, 8),
            decoration: BoxDecoration(color: AppTheme.card, borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.divider)),
            child: SizedBox(height: 180, child: _buildChart(meds))),
          const SizedBox(height: 20),

          // Latest metrics
          const Text('Latest metrics', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          if (metrics.isEmpty)
            Container(padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(color: AppTheme.card, borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.divider)),
              child: Center(child: Text('No metrics yet', style: TextStyle(color: AppTheme.textMuted))))
          else ..._buildLatestMetrics(metrics),

          // Mood summary
          if (symptoms.isNotEmpty) ...[
            const SizedBox(height: 20),
            const Text('Recent mood', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppTheme.card, borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.divider)),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: symptoms.take(7).map((s) => Column(children: [
                  Text(['😞','😟','😐','🙂','😊'][s.mood - 1], style: const TextStyle(fontSize: 24)),
                  const SizedBox(height: 4),
                  Text(DateFormat('d/M').format(s.date), style: const TextStyle(fontSize: 10, color: AppTheme.textMuted)),
                ])).toList())),
          ],
        ])),
    );
  }

  Widget _buildChart(List<Medication> meds) {
    if (meds.isEmpty) return Center(child: Text('Add meds to see chart', style: TextStyle(color: AppTheme.textMuted)));
    return BarChart(BarChartData(
      alignment: BarChartAlignment.spaceAround, maxY: 100,
      barTouchData: BarTouchData(touchTooltipData: BarTouchTooltipData(
        getTooltipItem: (g, gi, r, ri) => BarTooltipItem('${r.toY.toStringAsFixed(0)}%',
          const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)))),
      titlesData: FlTitlesData(
        bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true,
          getTitlesWidget: (v, m) => Padding(padding: const EdgeInsets.only(top: 8),
            child: Text(DateFormat('E').format(DateTime.now().subtract(Duration(days: 6 - v.toInt()))),
              style: const TextStyle(fontSize: 11, color: AppTheme.textMuted))))),
        leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 28,
          getTitlesWidget: (v, m) => v % 50 != 0 ? const SizedBox() :
            Text('${v.toInt()}', style: const TextStyle(fontSize: 10, color: AppTheme.textMuted)))),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false))),
      gridData: FlGridData(show: true, drawVerticalLine: false, horizontalInterval: 50,
        getDrawingHorizontalLine: (_) => FlLine(color: AppTheme.divider, strokeWidth: 0.5)),
      borderData: FlBorderData(show: false),
      barGroups: List.generate(7, (i) {
        final d = DateTime.now().subtract(Duration(days: 6 - i));
        final ds = DateTime(d.year, d.month, d.day);
        final de = ds.add(const Duration(days: 1));
        int total = 0, taken = 0;
        for (final med in meds) {
          for (final h in med.history) {
            final hd = DateTime.tryParse(h['date'] ?? '');
            if (hd != null && hd.isAfter(ds) && hd.isBefore(de)) { total++; if (h['taken'] == true) taken++; }
          }
        }
        final rate = total > 0 ? taken / total * 100 : 0.0;
        return BarChartGroupData(x: i, barRods: [BarChartRodData(
          toY: rate, width: 24,
          color: rate >= 80 ? AppTheme.primary : rate >= 50 ? AppTheme.warning : AppTheme.divider,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(6)))]);
      }),
    ));
  }

  List<Widget> _buildLatestMetrics(List metrics) {
    final Map<String, dynamic> latest = {};
    for (final m in metrics) {
      if (!latest.containsKey(m.type) || m.date.isAfter(latest[m.type]!.date)) latest[m.type] = m;
    }
    const icons = {'blood_pressure': Icons.speed, 'heart_rate': Icons.favorite, 'glucose': Icons.bloodtype,
      'weight': Icons.monitor_weight, 'temperature': Icons.thermostat, 'oxygen': Icons.air};
    return latest.values.map<Widget>((m) => Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(color: AppTheme.card, borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.divider)),
      child: Row(children: [
        Container(width: 40, height: 40,
          decoration: BoxDecoration(color: AppTheme.primaryFaint, borderRadius: BorderRadius.circular(10)),
          child: Icon(icons[m.type] ?? Icons.analytics, color: AppTheme.primary, size: 20)),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(m.displayType, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
          Text(DateFormat('MMM d, HH:mm').format(m.date), style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
        ])),
        Text(m.displayValue, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppTheme.primary)),
      ]),
    )).toList();
  }
}

class _CircleStat extends StatelessWidget {
  final double percent; final String label; final Color color; final String centerText;
  const _CircleStat({required this.percent, required this.label, required this.color, required this.centerText});
  @override
  Widget build(BuildContext context) => Column(children: [
    CircularPercentIndicator(radius: 36, lineWidth: 6, percent: percent.clamp(0, 1),
      animation: true, animationDuration: 800, circularStrokeCap: CircularStrokeCap.round,
      progressColor: color, backgroundColor: AppTheme.divider,
      center: Text(centerText, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color))),
    const SizedBox(height: 8),
    Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
  ]);
}

class _StreakBadge extends StatelessWidget {
  final int streak;
  const _StreakBadge({required this.streak});
  @override
  Widget build(BuildContext context) {
    final Color c;
    final String t;
    if (streak >= 30) { c = AppTheme.streakGold; t = 'Gold streak — $streak days!'; }
    else if (streak >= 14) { c = AppTheme.streakSilver; t = 'Silver streak — $streak days!'; }
    else { c = AppTheme.streakBronze; t = 'Bronze streak — $streak days!'; }
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: c.withOpacity(0.1), borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.withOpacity(0.3))),
      child: Row(children: [
        Icon(Icons.emoji_events_rounded, color: c, size: 28),
        const SizedBox(width: 12),
        Expanded(child: Text(t, style: TextStyle(fontWeight: FontWeight.w600, color: c, fontSize: 14))),
      ]));
  }
}
