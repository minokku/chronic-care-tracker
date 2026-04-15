import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers.dart';
import '../models/medication.dart';
import '../services/notifications_service.dart';
import '../theme.dart';

class EditMedScreen extends ConsumerStatefulWidget {
  final String medicationId;
  const EditMedScreen({super.key, required this.medicationId});
  @override
  ConsumerState<EditMedScreen> createState() => _EditMedScreenState();
}

class _EditMedScreenState extends ConsumerState<EditMedScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _dosageCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final _pillsCtrl = TextEditingController();
  final List<TimeOfDay> _times = [];
  bool _saving = false;
  Medication? _med;

  @override
  void initState() {
    super.initState();
    _med = ref.read(medServiceProvider).getById(widget.medicationId);
    if (_med != null) {
      _nameCtrl.text = _med!.name; _dosageCtrl.text = _med!.dosage;
      _notesCtrl.text = _med!.notes ?? '';
      _pillsCtrl.text = _med!.pillsRemaining?.toString() ?? '';
      for (final t in _med!.scheduleTimes) _times.add(TimeOfDay(hour: t['hour']!, minute: t['minute']!));
    }
  }

  @override
  void dispose() { for (final c in [_nameCtrl, _dosageCtrl, _notesCtrl, _pillsCtrl]) c.dispose(); super.dispose(); }

  String _formatSchedule() => _times.map((t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}').join(',');

  Future<void> _save() async {
    if (_med == null || !_formKey.currentState!.validate() || _times.isEmpty) return;
    setState(() => _saving = true);
    final updated = _med!.copyWith(name: _nameCtrl.text.trim(), dosage: _dosageCtrl.text.trim(),
      schedule: _formatSchedule(), notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      pillsRemaining: int.tryParse(_pillsCtrl.text.trim()));
    await ref.read(medsProvider.notifier).update(updated);
    final notif = NotificationsService();
    await notif.cancelForMedication(_med!);
    await notif.scheduleForMedication(updated);
    if (mounted) { Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Updated'), backgroundColor: AppTheme.success)); }
  }

  @override
  Widget build(BuildContext context) {
    if (_med == null) return Scaffold(appBar: AppBar(title: const Text('Edit')), body: const Center(child: Text('Not found')));
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Medication')),
      body: SingleChildScrollView(padding: const EdgeInsets.all(16), child: Form(key: _formKey,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          TextFormField(controller: _nameCtrl, validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
            decoration: const InputDecoration(labelText: 'Name', prefixIcon: Icon(Icons.medication))),
          const SizedBox(height: 16),
          TextFormField(controller: _dosageCtrl, validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
            decoration: const InputDecoration(labelText: 'Dosage', prefixIcon: Icon(Icons.science))),
          const SizedBox(height: 16),
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            const Text('Schedule', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            TextButton.icon(onPressed: () async {
              final t = await showTimePicker(context: context, initialTime: TimeOfDay.now());
              if (t != null) setState(() => _times.add(t));
            }, icon: const Icon(Icons.add_alarm), label: const Text('Add')),
          ]),
          Wrap(spacing: 8, runSpacing: 8, children: _times.asMap().entries.map((e) =>
            Chip(avatar: const Icon(Icons.access_time, size: 18), label: Text(e.value.format(context)),
              onDeleted: () => setState(() => _times.removeAt(e.key)))).toList()),
          const SizedBox(height: 16),
          TextFormField(controller: _pillsCtrl, keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Pills remaining', prefixIcon: Icon(Icons.inventory_2_outlined))),
          const SizedBox(height: 16),
          TextFormField(controller: _notesCtrl, maxLines: 2,
            decoration: const InputDecoration(labelText: 'Notes', prefixIcon: Icon(Icons.notes))),
          const SizedBox(height: 24),
          SizedBox(height: 50, child: ElevatedButton.icon(onPressed: _saving ? null : _save,
            icon: _saving ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Icon(Icons.save),
            label: const Text('Update'))),

          if (_med!.history.isNotEmpty) ...[
            const SizedBox(height: 32),
            const Text('History', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.primary)),
            const SizedBox(height: 8),
            ...(_med!.history.reversed.take(20).map((h) {
              final d = DateTime.tryParse(h['date'] ?? '');
              final t = h['taken'] == true;
              return ListTile(dense: true,
                leading: Icon(t ? Icons.check_circle : Icons.cancel, color: t ? AppTheme.success : AppTheme.error, size: 20),
                title: Text(t ? 'Taken' : 'Missed'),
                trailing: d != null ? Text(DateFormat('MMM d, HH:mm').format(d), style: const TextStyle(fontSize: 12)) : null);
            })),
          ],
          const SizedBox(height: 40),
        ]))),
    );
  }
}
