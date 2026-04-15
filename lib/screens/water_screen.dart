import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../providers.dart';
import '../services/water_service.dart';
import '../theme.dart';

class WaterScreen extends ConsumerStatefulWidget {
  const WaterScreen({super.key});
  @override
  ConsumerState<WaterScreen> createState() => _WaterScreenState();
}

class _WaterScreenState extends ConsumerState<WaterScreen> {
  late WaterService _service;

  @override
  void initState() {
    super.initState();
    _service = ref.read(waterServiceProvider);
  }

  void _add(int ml) {
    _service.addGlass(ml);
    ref.read(waterIntakeProvider.notifier).state = _service.getTodayIntake();
  }

  void _remove(int ml) {
    _service.removeGlass(ml);
    ref.read(waterIntakeProvider.notifier).state = _service.getTodayIntake();
  }

  @override
  Widget build(BuildContext context) {
    final intake = ref.watch(waterIntakeProvider);
    final progress = (intake / WaterService.dailyGoalMl).clamp(0.0, 1.0);
    final weekly = _service.getWeeklyData();

    return Scaffold(
      appBar: AppBar(title: const Text('Water Intake'), backgroundColor: AppTheme.card),
      backgroundColor: AppTheme.surface,
      body: SingleChildScrollView(padding: const EdgeInsets.all(20), child: Column(children: [
        // Main circle
        Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(color: AppTheme.card, borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppTheme.divider)),
          child: Column(children: [
            CircularPercentIndicator(radius: 90, lineWidth: 12,
              percent: progress, animation: true, animationDuration: 800,
              circularStrokeCap: CircularStrokeCap.round,
              progressColor: AppTheme.water, backgroundColor: AppTheme.waterSurface,
              center: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.water_drop_rounded, size: 32, color: AppTheme.water),
                const SizedBox(height: 8),
                Text('$intake ml', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
                Text('of ${WaterService.dailyGoalMl} ml', style: const TextStyle(fontSize: 13, color: AppTheme.textMuted)),
              ])),
            const SizedBox(height: 24),

            // Quick add buttons
            Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
              _WaterBtn(ml: 150, label: 'Glass', icon: Icons.local_drink, onTap: () => _add(150)),
              _WaterBtn(ml: 250, label: 'Cup', icon: Icons.coffee, onTap: () => _add(250)),
              _WaterBtn(ml: 500, label: 'Bottle', icon: Icons.water_drop, onTap: () => _add(500)),
            ]),
            const SizedBox(height: 12),
            TextButton.icon(onPressed: () => _remove(150),
              icon: const Icon(Icons.remove_circle_outline, size: 18),
              label: const Text('Remove glass', style: TextStyle(fontSize: 13))),
          ])),
        const SizedBox(height: 20),

        // Weekly summary
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: AppTheme.card, borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.divider)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('This week', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: weekly.entries.map((e) {
                final pct = (e.value / WaterService.dailyGoalMl).clamp(0.0, 1.0);
                return Column(children: [
                  SizedBox(height: 80, width: 24, child: Stack(alignment: Alignment.bottomCenter, children: [
                    Container(width: 24, height: 80,
                      decoration: BoxDecoration(color: AppTheme.waterSurface, borderRadius: BorderRadius.circular(12))),
                    AnimatedContainer(duration: const Duration(milliseconds: 500),
                      width: 24, height: 80 * pct,
                      decoration: BoxDecoration(
                        color: pct >= 1.0 ? AppTheme.primary : AppTheme.water,
                        borderRadius: BorderRadius.circular(12))),
                  ])),
                  const SizedBox(height: 6),
                  Text(e.key, style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                ]);
              }).toList()),
          ])),
        const SizedBox(height: 20),

        // Tips
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppTheme.waterSurface, borderRadius: BorderRadius.circular(16)),
          child: const Row(children: [
            Icon(Icons.lightbulb_outline, color: AppTheme.water, size: 20),
            SizedBox(width: 12),
            Expanded(child: Text('Drinking water regularly helps medication absorption and kidney function.',
              style: TextStyle(fontSize: 13, color: AppTheme.textBody))),
          ])),
      ])),
    );
  }
}

class _WaterBtn extends StatelessWidget {
  final int ml; final String label; final IconData icon; final VoidCallback onTap;
  const _WaterBtn({required this.ml, required this.label, required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(onTap: onTap, child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(color: AppTheme.waterSurface, borderRadius: BorderRadius.circular(14)),
      child: Column(children: [
        Icon(icon, color: AppTheme.water, size: 24),
        const SizedBox(height: 4),
        Text('+$ml ml', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.water)),
        Text(label, style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
      ])));
  }
}
