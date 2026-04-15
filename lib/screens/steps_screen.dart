import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../providers.dart';
import '../services/step_service.dart';
import '../theme.dart';

class StepsScreen extends ConsumerStatefulWidget {
  const StepsScreen({super.key});
  @override
  ConsumerState<StepsScreen> createState() => _StepsScreenState();
}

class _StepsScreenState extends ConsumerState<StepsScreen> {
  late StepService _service;
  bool _syncing = false;

  @override
  void initState() {
    super.initState();
    _service = ref.read(stepServiceProvider);
    _syncHealth(); // auto-sync on screen open
  }

  Future<void> _syncHealth() async {
    setState(() => _syncing = true);
    final steps = await _service.syncFromHealthPlatform();
    ref.read(stepCountProvider.notifier).state = steps;
    if (mounted) setState(() => _syncing = false);
  }

  void _addQuick(int steps) {
    _service.addSteps(steps);
    ref.read(stepCountProvider.notifier).state = _service.getTodaySteps();
  }

  @override
  Widget build(BuildContext context) {
    final steps = ref.watch(stepCountProvider);
    final progress = (steps / StepService.dailyGoal).clamp(0.0, 1.0);
    final weekly = _service.getWeeklyData();
    final cals = (steps * 0.04).round();
    final km = (steps * 0.000762).toStringAsFixed(1);

    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: const Text('Step Counter'),
        backgroundColor: AppTheme.card,
        actions: [
          IconButton(
            onPressed: _syncing ? null : _syncHealth,
            tooltip: 'Sync Google Fit',
            icon: _syncing
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.sync),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(color: AppTheme.card, borderRadius: BorderRadius.circular(24), border: Border.all(color: AppTheme.divider)),
              child: Column(
                children: [
                  CircularPercentIndicator(
                    radius: 90, lineWidth: 12, percent: progress,
                    animation: true, animationDuration: 800,
                    circularStrokeCap: CircularStrokeCap.round,
                    progressColor: AppTheme.primary, backgroundColor: AppTheme.primaryFaint,
                    center: Column(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.directions_walk_rounded, size: 28, color: AppTheme.primary),
                      const SizedBox(height: 8),
                      Text('$steps', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
                      Text('of ${StepService.dailyGoal}', style: const TextStyle(fontSize: 13, color: AppTheme.textMuted)),
                    ]),
                  ),
                  const SizedBox(height: 24),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                    _Stat(Icons.local_fire_department, '$cals', 'kcal', Colors.orange),
                    _Stat(Icons.straighten, km, 'km', AppTheme.info),
                    _Stat(Icons.timer_outlined, '${(steps / 100).round()}', 'min', AppTheme.accent),
                  ]),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Sync status
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: _syncing ? AppTheme.primaryFaint : AppTheme.primaryFaint, borderRadius: BorderRadius.circular(14)),
              child: Row(children: [
                Icon(_syncing ? Icons.sync : Icons.fitness_center, color: AppTheme.primary, size: 20),
                const SizedBox(width: 10),
                Expanded(child: Text(
                  _syncing ? 'Syncing with Google Fit...' : 'Tap sync to update from Google Fit / Health Connect',
                  style: const TextStyle(fontSize: 13, color: AppTheme.textBody),
                )),
              ]),
            ),
            const SizedBox(height: 16),

            // Manual add
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppTheme.card, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.divider)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Add manually', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.textDark)),
                const SizedBox(height: 12),
                Row(children: [1000, 2000, 5000].map((s) => Expanded(child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: GestureDetector(
                    onTap: () => _addQuick(s),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      decoration: BoxDecoration(color: AppTheme.primaryFaint, borderRadius: BorderRadius.circular(12)),
                      child: Center(child: Text('+$s', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppTheme.primary))),
                    ),
                  ),
                ))).toList()),
              ]),
            ),
            const SizedBox(height: 16),

            // Weekly
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: AppTheme.card, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppTheme.divider)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('This week', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.textDark)),
                const SizedBox(height: 16),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: weekly.entries.map((e) {
                  final pct = (e.value / StepService.dailyGoal).clamp(0.0, 1.0);
                  return Column(children: [
                    SizedBox(height: 80, width: 24, child: Stack(alignment: Alignment.bottomCenter, children: [
                      Container(width: 24, height: 80, decoration: BoxDecoration(color: AppTheme.primaryFaint, borderRadius: BorderRadius.circular(12))),
                      AnimatedContainer(duration: const Duration(milliseconds: 500), width: 24, height: 80 * pct,
                        decoration: BoxDecoration(color: pct >= 1.0 ? AppTheme.success : AppTheme.primary, borderRadius: BorderRadius.circular(12))),
                    ])),
                    const SizedBox(height: 6),
                    Text(e.key, style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                  ]);
                }).toList()),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final IconData icon; final String value; final String unit; final Color color;
  const _Stat(this.icon, this.value, this.unit, this.color);
  @override
  Widget build(BuildContext context) => Column(children: [
    Icon(icon, color: color, size: 22),
    const SizedBox(height: 6),
    Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: color)),
    Text(unit, style: const TextStyle(fontSize: 11, color: AppTheme.textMuted)),
  ]);
}
