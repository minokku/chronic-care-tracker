import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../providers.dart';
import '../models/medication.dart';
import '../services/sync_service.dart';
import '../services/notifications_service.dart';
import '../services/step_service.dart';
import '../theme.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _syncing = false;

  String get _greeting {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  void initState() {
    super.initState();
    // Refresh data from Hive on screen load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(medsProvider.notifier).refresh();
      ref.read(stepCountProvider.notifier).state =
          ref.read(stepServiceProvider).getTodaySteps();
    });
  }

  Future<void> _sync() async {
    setState(() => _syncing = true);
    final s = await SyncService().syncAll();
    if (mounted) {
      ref.read(medsProvider.notifier).refresh();
      ref.read(healthMetricsProvider.notifier).refresh();
      ref.read(symptomsProvider.notifier).refresh();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(s == SyncStatus.success ? 'Synced' : 'Saved locally'),
        backgroundColor: s == SyncStatus.success ? AppTheme.success : AppTheme.warning,
      ));
    }
    if (mounted) setState(() => _syncing = false);
  }

  /// When user marks medication as taken — NO notification, just save silently
  /// When user unchecks — record as missed
  Future<void> _toggle(Medication med, bool value) async {
    await ref.read(medsProvider.notifier).recordTake(med.id, value);

    // If taken, cancel the upcoming "missed" follow-up notification
    if (value) {
      final notif = NotificationsService();
      for (int i = 0; i < med.scheduleTimes.length; i++) {
        await notif.cancelMissedCheck(med.id.hashCode + i + 1000);
      }
    }

    // Check refill status
    if (value) {
      final updated = ref.read(medServiceProvider).getById(med.id);
      if (updated != null && updated.needsRefill) {
        await NotificationsService().scheduleRefillReminder(updated);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final meds = ref.watch(medsProvider);
    final profile = ref.watch(profileProvider);
    final interactions = ref.read(interactionServiceProvider)
        .checkInteractions(meds.map((m) => m.name).toList());
    final taken = meds.where((m) => m.taken).length;
    final rate = meds.isEmpty ? 0.0 : taken / meds.length;
    final bestStreak = meds.isEmpty
        ? 0
        : meds.map((m) => m.currentStreak).reduce((a, b) => a > b ? a : b);
    final steps = ref.watch(stepCountProvider);
    final name = profile?.name.split(' ').first ?? '';

    return Scaffold(
      backgroundColor: AppTheme.surface,
      body: CustomScrollView(
        slivers: [
          // Header
          SliverToBoxAdapter(
            child: Container(
              padding: EdgeInsets.fromLTRB(
                  24, MediaQuery.of(context).padding.top + 16, 24, 24),
              decoration: const BoxDecoration(
                color: AppTheme.card,
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(28)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('$_greeting${name.isNotEmpty ? ',' : ''}',
                              style: const TextStyle(
                                  fontSize: 15, color: AppTheme.textMuted)),
                          if (name.isNotEmpty)
                            Text(name,
                                style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textDark)),
                        ],
                      ),
                      Row(children: [
                        _HeaderBtn(
                            icon: Icons.sync,
                            loading: _syncing,
                            onTap: _sync),
                      ]),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Adherence + streak + steps
                  Row(
                    children: [
                      CircularPercentIndicator(
                        radius: 48,
                        lineWidth: 8,
                        percent: rate.clamp(0, 1),
                        animation: true,
                        animationDuration: 800,
                        circularStrokeCap: CircularStrokeCap.round,
                        progressColor: rate >= 0.8
                            ? AppTheme.primary
                            : rate >= 0.5
                                ? AppTheme.warning
                                : AppTheme.error,
                        backgroundColor: AppTheme.divider,
                        center: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('${(rate * 100).toStringAsFixed(0)}%',
                                style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textDark)),
                            const Text('today',
                                style: TextStyle(
                                    fontSize: 11, color: AppTheme.textMuted)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        child: Column(children: [
                          Row(children: [
                            _MiniStat(
                                icon: Icons.check_circle_rounded,
                                color: AppTheme.success,
                                value: '$taken/${meds.length}',
                                label: 'Taken'),
                            const SizedBox(width: 16),
                            _MiniStat(
                                icon: Icons.local_fire_department_rounded,
                                color: Colors.orange,
                                value: '$bestStreak',
                                label: 'Streak'),
                          ]),
                          const SizedBox(height: 12),
                          Row(children: [
                            _MiniStat(
                                icon: Icons.medication_rounded,
                                color: AppTheme.info,
                                value: '${meds.length}',
                                label: 'Meds'),
                            const SizedBox(width: 16),
                            _MiniStat(
                                icon: Icons.directions_walk_rounded,
                                color: AppTheme.accent,
                                value: '$steps',
                                label: 'Steps'),
                          ]),
                        ]),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Quick actions
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(children: [
                  _QuickAction(
                      icon: Icons.add_rounded,
                      label: 'Add Med',
                      color: AppTheme.primary,
                      onTap: () => context.push('/add-med')),
                  _QuickAction(
                      icon: Icons.directions_walk_rounded,
                      label: 'Steps',
                      color: AppTheme.accent,
                      onTap: () => context.push('/steps')),
                  _QuickAction(
                      icon: Icons.water_drop_rounded,
                      label: 'Water',
                      color: AppTheme.water,
                      onTap: () => context.push('/water')),
                  _QuickAction(
                      icon: Icons.medical_information_outlined,
                      label: 'Diseases',
                      color: const Color(0xFF8E44AD),
                      onTap: () => context.push('/diseases')),
                  _QuickAction(
                      icon: Icons.description_outlined,
                      label: 'Report',
                      color: AppTheme.info,
                      onTap: () => context.push('/report')),
                  _QuickAction(
                      icon: Icons.people_alt_outlined,
                      label: 'Caregiver',
                      color: AppTheme.streakBronze,
                      onTap: () => context.push('/caregiver')),
                ]),
              ),
            ),
          ),

          // Interaction warnings
          if (interactions.isNotEmpty)
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF5E6),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.warning.withOpacity(0.3)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.warning_amber_rounded,
                        color: AppTheme.warning, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Drug Interactions',
                              style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                  color: Color(0xFFB8860B))),
                          const SizedBox(height: 4),
                          ...interactions.take(3).map((i) => Text(
                              i['warning'] ?? '',
                              style: const TextStyle(
                                  fontSize: 12, color: AppTheme.textBody))),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Refill alerts
          ...meds.where((m) => m.needsRefill).map((m) => SliverToBoxAdapter(
                child: Container(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 3),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFDECEA),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(children: [
                    const Icon(Icons.medication_liquid,
                        color: AppTheme.error, size: 18),
                    const SizedBox(width: 10),
                    Text(
                        '${m.name} — ${m.pillsRemaining} pills left (~${m.daysUntilRefill}d)',
                        style: const TextStyle(
                            fontSize: 13, color: AppTheme.error)),
                  ]),
                ),
              )),

          // Section header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Today's medications",
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textDark)),
                  Text('$taken of ${meds.length}',
                      style: const TextStyle(
                          fontSize: 13, color: AppTheme.textMuted)),
                ],
              ),
            ),
          ),

          // Medication list
          if (meds.isEmpty)
            SliverToBoxAdapter(
              child: Container(
                margin: const EdgeInsets.all(20),
                padding: const EdgeInsets.all(40),
                decoration: BoxDecoration(
                  color: AppTheme.card,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppTheme.divider),
                ),
                child: Column(children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                        color: AppTheme.primaryFaint, shape: BoxShape.circle),
                    child: const Icon(Icons.medication_outlined,
                        size: 40, color: AppTheme.primary),
                  ),
                  const SizedBox(height: 16),
                  const Text('No medications yet',
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  const Text('Tap "Add Med" to get started',
                      style:
                          TextStyle(fontSize: 13, color: AppTheme.textMuted)),
                ]),
              ),
            )
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (ctx, i) {
                  final med = meds[i];
                  return _MedCard(
                    med: med,
                    onToggle: (v) => _toggle(med, v),
                    onTap: () => context.push('/edit-med?id=${med.id}'),
                    onDelete: () => _confirmDelete(med),
                  );
                },
                childCount: meds.length,
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  void _confirmDelete(Medication med) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete medication?'),
        content: Text('Remove "${med.name}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await NotificationsService().cancelForMedication(med);
              await ref.read(medsProvider.notifier).remove(med.id);
            },
            style: TextButton.styleFrom(foregroundColor: AppTheme.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _HeaderBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool loading;
  const _HeaderBtn(
      {required this.icon, required this.onTap, this.loading = false});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42, height: 42,
        decoration: BoxDecoration(
            color: AppTheme.surface, borderRadius: BorderRadius.circular(12)),
        child: loading
            ? const Padding(
                padding: EdgeInsets.all(11),
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: AppTheme.primary))
            : Icon(icon, size: 20, color: AppTheme.textBody),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String value;
  final String label;
  const _MiniStat(
      {required this.icon,
      required this.color,
      required this.value,
      required this.label});
  @override
  Widget build(BuildContext context) => Expanded(
        child: Row(children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(value,
                style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w700, color: color)),
            Text(label,
                style:
                    const TextStyle(fontSize: 10, color: AppTheme.textMuted)),
          ]),
        ]),
      );
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QuickAction(
      {required this.icon,
      required this.label,
      required this.color,
      required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 76,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
              color: color.withOpacity(0.08),
              borderRadius: BorderRadius.circular(14)),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 6),
            Text(label,
                style: TextStyle(
                    fontSize: 10, fontWeight: FontWeight.w600, color: color),
                textAlign: TextAlign.center),
          ]),
        ),
      );
}

class _MedCard extends StatelessWidget {
  final Medication med;
  final ValueChanged<bool> onToggle;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  const _MedCard(
      {required this.med,
      required this.onToggle,
      required this.onTap,
      required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      decoration: BoxDecoration(
        color: med.taken ? AppTheme.primaryFaint : AppTheme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
            color:
                med.taken ? AppTheme.primary.withOpacity(0.2) : AppTheme.divider),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          child: Row(children: [
            GestureDetector(
              onTap: () => onToggle(!med.taken),
              child: Container(
                width: 32, height: 32,
                decoration: BoxDecoration(
                  color: med.taken ? AppTheme.primary : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                      color: med.taken ? AppTheme.primary : AppTheme.textHint,
                      width: 2),
                ),
                child: med.taken
                    ? const Icon(Icons.check_rounded,
                        size: 18, color: Colors.white)
                    : null,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child:
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(med.name,
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        decoration:
                            med.taken ? TextDecoration.lineThrough : null,
                        color: med.taken ? AppTheme.textMuted : AppTheme.textDark)),
                const SizedBox(height: 3),
                Row(children: [
                  Text(med.dosage,
                      style: const TextStyle(
                          fontSize: 12, color: AppTheme.textBody)),
                  Container(
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      width: 3, height: 3,
                      decoration: const BoxDecoration(
                          color: AppTheme.textHint, shape: BoxShape.circle)),
                  Text(med.schedule,
                      style: const TextStyle(
                          fontSize: 12, color: AppTheme.textBody)),
                ]),
                if (med.currentStreak > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                          color: Colors.orange.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8)),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.local_fire_department,
                            size: 12, color: Colors.orange),
                        Text(' ${med.currentStreak}d',
                            style: const TextStyle(
                                fontSize: 11,
                                color: Colors.orange,
                                fontWeight: FontWeight.w600)),
                      ]),
                    ),
                  ),
              ]),
            ),
            if (med.needsRefill)
              Container(
                margin: const EdgeInsets.only(right: 4),
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                    color: AppTheme.error.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8)),
                child: Text('${med.pillsRemaining}',
                    style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.error,
                        fontWeight: FontWeight.w700)),
              ),
            PopupMenuButton<String>(
              icon:
                  const Icon(Icons.more_vert, size: 18, color: AppTheme.textMuted),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'edit', child: Text('Edit')),
                const PopupMenuItem(
                    value: 'delete',
                    child:
                        Text('Delete', style: TextStyle(color: AppTheme.error))),
              ],
              onSelected: (v) {
                if (v == 'edit') onTap();
                if (v == 'delete') onDelete();
              },
            ),
          ]),
        ),
      ),
    );
  }
}
