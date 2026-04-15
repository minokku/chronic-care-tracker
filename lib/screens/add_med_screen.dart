import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers.dart';
import '../services/notifications_service.dart';
import '../data/disease_database.dart';
import '../theme.dart';

class AddMedScreen extends ConsumerStatefulWidget {
  const AddMedScreen({super.key});
  @override
  ConsumerState<AddMedScreen> createState() => _AddMedScreenState();
}

class _AddMedScreenState extends ConsumerState<AddMedScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _dosageCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _totalPillsCtrl = TextEditingController();
  final _perDoseCtrl = TextEditingController(text: '1');
  final List<TimeOfDay> _times = [];
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_nameCtrl, _dosageCtrl, _notesCtrl, _totalPillsCtrl, _perDoseCtrl]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _addTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            timePickerTheme: TimePickerThemeData(
              backgroundColor: AppTheme.card,
              hourMinuteColor: AppTheme.primaryFaint,
              hourMinuteTextColor: AppTheme.textDark,
              dialHandColor: AppTheme.primary,
              dialBackgroundColor: AppTheme.primaryFaint,
              dialTextColor: AppTheme.textDark,
              entryModeIconColor: AppTheme.primary,
              dayPeriodColor: AppTheme.primarySurface,
              dayPeriodTextColor: AppTheme.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              hourMinuteShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            colorScheme: Theme.of(context).colorScheme.copyWith(
              primary: AppTheme.primary,
              onPrimary: Colors.white,
              surface: AppTheme.card,
              onSurface: AppTheme.textDark,
            ),
          ),
          child: child!,
        );
      },
    );
    if (time != null) setState(() => _times.add(time));
  }

  String _formatSchedule() => _times
      .map((t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}')
      .join(',');

  void _showDiseasePicker() {
    String search = '';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => StatefulBuilder(builder: (ctx, setSheet) {
        final results = search.isEmpty
            ? DiseaseDatabase.diseases
            : DiseaseDatabase.search(search);
        return DraggableScrollableSheet(
          initialChildSize: 0.75, minChildSize: 0.5, maxChildSize: 0.95,
          expand: false,
          builder: (ctx, scroll) => Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(child: Container(width: 40, height: 4,
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(color: AppTheme.divider, borderRadius: BorderRadius.circular(2)))),
                  const Text('Pick from database',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
                  const SizedBox(height: 12),
                  TextField(
                    onChanged: (v) => setSheet(() => search = v),
                    decoration: const InputDecoration(
                      hintText: 'Search diseases or medications...',
                      prefixIcon: Icon(Icons.search, size: 20, color: AppTheme.textMuted),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: scroll,
                itemCount: results.length,
                padding: const EdgeInsets.only(bottom: 20),
                itemBuilder: (ctx, i) {
                  final d = results[i];
                  return ExpansionTile(
                    leading: Container(width: 36, height: 36,
                      decoration: BoxDecoration(color: AppTheme.primaryFaint, borderRadius: BorderRadius.circular(8)),
                      child: const Icon(Icons.medical_information_outlined, size: 18, color: AppTheme.primary)),
                    title: Text(d.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppTheme.textDark)),
                    subtitle: Text(d.nameRu, style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
                    children: d.commonMedications.map((med) => ListTile(
                      dense: true,
                      leading: const Icon(Icons.medication_rounded, size: 18, color: AppTheme.primary),
                      title: Text(med, style: const TextStyle(fontSize: 14, color: AppTheme.textDark)),
                      trailing: const Icon(Icons.add_circle_outline, size: 18, color: AppTheme.primary),
                      onTap: () {
                        setState(() => _nameCtrl.text = med);
                        Navigator.pop(ctx);
                      },
                    )).toList(),
                  );
                },
              ),
            ),
          ]),
        );
      }),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_times.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one time'), backgroundColor: AppTheme.warning));
      return;
    }
    setState(() => _saving = true);
    final totalPills = int.tryParse(_totalPillsCtrl.text.trim());
    final perDose = int.tryParse(_perDoseCtrl.text.trim()) ?? 1;
    final med = ref.read(medServiceProvider).createMed(
      name: _nameCtrl.text.trim(),
      dosage: _dosageCtrl.text.trim(),
      schedule: _formatSchedule(),
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      totalPills: totalPills,
      pillsPerDose: perDose,
    );
    await ref.read(medsProvider.notifier).add(med);
    await NotificationsService().scheduleForMedication(med);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${med.name} added'), backgroundColor: AppTheme.success));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(title: const Text('Add Medication'), backgroundColor: AppTheme.card),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Disease picker
              GestureDetector(
                onTap: _showDiseasePicker,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryFaint,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppTheme.primary.withOpacity(0.2)),
                  ),
                  child: Row(children: [
                    Container(width: 40, height: 40,
                      decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                      child: const Icon(Icons.medical_information_outlined, color: AppTheme.primary, size: 20)),
                    const SizedBox(width: 14),
                    const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Pick from disease database',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.primary)),
                      Text('16 conditions with medications',
                        style: TextStyle(fontSize: 12, color: AppTheme.textMuted)),
                    ])),
                    const Icon(Icons.chevron_right, color: AppTheme.primary),
                  ]),
                ),
              ),
              const SizedBox(height: 16),

              TextFormField(
                controller: _nameCtrl,
                validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                decoration: const InputDecoration(
                  labelText: 'Medication Name', hintText: 'e.g. Metformin',
                  prefixIcon: Icon(Icons.medication, size: 20, color: AppTheme.textMuted)),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _dosageCtrl,
                validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
                decoration: const InputDecoration(
                  labelText: 'Dosage', hintText: 'e.g. 500 mg',
                  prefixIcon: Icon(Icons.science_outlined, size: 20, color: AppTheme.textMuted)),
              ),
              const SizedBox(height: 18),

              // Schedule
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text('Schedule', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.textDark)),
                TextButton.icon(
                  onPressed: _addTime,
                  icon: const Icon(Icons.add_alarm, size: 18),
                  label: const Text('Add Time'),
                ),
              ]),
              if (_times.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(color: AppTheme.inputBg, borderRadius: BorderRadius.circular(14)),
                  child: const Center(child: Text('Tap "Add Time" to set reminders',
                    style: TextStyle(color: AppTheme.textMuted, fontSize: 13))))
              else
                Wrap(spacing: 8, runSpacing: 8, children: _times.asMap().entries.map((e) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryFaint,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppTheme.primary.withOpacity(0.2)),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.access_time, size: 16, color: AppTheme.primary),
                      const SizedBox(width: 6),
                      Text(e.value.format(context),
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.primaryDark)),
                      const SizedBox(width: 6),
                      GestureDetector(
                        onTap: () => setState(() => _times.removeAt(e.key)),
                        child: const Icon(Icons.close, size: 16, color: AppTheme.textMuted),
                      ),
                    ]),
                  );
                }).toList()),
              const SizedBox(height: 18),

              // Refill
              const Text('Refill tracking', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.textDark)),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: TextFormField(
                  controller: _totalPillsCtrl, keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Total pills',
                    prefixIcon: Icon(Icons.inventory_2_outlined, size: 20, color: AppTheme.textMuted)))),
                const SizedBox(width: 12),
                Expanded(child: TextFormField(
                  controller: _perDoseCtrl, keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Per dose',
                    prefixIcon: Icon(Icons.looks_one_outlined, size: 20, color: AppTheme.textMuted)))),
              ]),
              const SizedBox(height: 14),

              TextFormField(
                controller: _notesCtrl, maxLines: 2,
                decoration: const InputDecoration(labelText: 'Notes (optional)',
                  hintText: 'e.g. Take with food',
                  prefixIcon: Icon(Icons.notes_outlined, size: 20, color: AppTheme.textMuted)),
              ),
              const SizedBox(height: 28),

              SizedBox(height: 54, child: ElevatedButton(
                onPressed: _saving ? null : _save,
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                child: _saving
                    ? const SizedBox(width: 22, height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                    : const Text('Save Medication', style: TextStyle(fontSize: 16)),
              )),
            ],
          ),
        ),
      ),
    );
  }
}
