import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers.dart';
import '../services/pdf_report_service.dart';
import '../theme.dart';

class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({super.key});
  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  int _days = 30;
  bool _generating = false;

  Future<void> _generate() async {
    setState(() => _generating = true);
    try {
      final profile = ref.read(profileProvider);
      final meds = ref.read(medsProvider);
      final metrics = ref.read(healthMetricsProvider);
      final symptoms = ref.read(symptomsProvider);
      await PdfReportService().generateAndShare(
        profile: profile, meds: meds, metrics: metrics, symptoms: symptoms, days: _days);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: AppTheme.error));
    } finally { if (mounted) setState(() => _generating = false); }
  }

  @override
  Widget build(BuildContext context) {
    final meds = ref.watch(medsProvider);
    final metrics = ref.watch(healthMetricsProvider);
    final symptoms = ref.watch(symptomsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Health Report')),
      body: Padding(padding: const EdgeInsets.all(20), child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          // Preview card
          Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Row(children: [
                Icon(Icons.description, color: AppTheme.primary, size: 28),
                SizedBox(width: 12),
                Text('PDF Report', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ]),
              const SizedBox(height: 16),
              const Text('Generate a comprehensive health report to share with your doctor. Includes:',
                style: TextStyle(fontSize: 14, color: AppTheme.textBody)),
              const SizedBox(height: 12),
              _item(Icons.person, 'Patient profile & medical info'),
              _item(Icons.medication, 'Medications with adherence rates'),
              _item(Icons.favorite, 'Health metrics history'),
              _item(Icons.mood, 'Symptom journal entries'),
              _item(Icons.bar_chart, 'Streak statistics'),
            ]))),
          const SizedBox(height: 20),

          // Report contents summary
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
              _stat('${meds.length}', 'Medications'),
              _stat('${metrics.length}', 'Metrics'),
              _stat('${symptoms.length}', 'Journal'),
            ]))),
          const SizedBox(height: 20),

          // Period selector
          const Text('Report period', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          SegmentedButton<int>(segments: const [
            ButtonSegment(value: 7, label: Text('7 days')),
            ButtonSegment(value: 14, label: Text('14 days')),
            ButtonSegment(value: 30, label: Text('30 days')),
            ButtonSegment(value: 90, label: Text('90 days')),
          ], selected: {_days},
            onSelectionChanged: (v) => setState(() => _days = v.first),
            style: ButtonStyle(
              backgroundColor: WidgetStateProperty.resolveWith((s) =>
                s.contains(WidgetState.selected) ? AppTheme.primary : Colors.transparent),
              foregroundColor: WidgetStateProperty.resolveWith((s) =>
                s.contains(WidgetState.selected) ? Colors.white : AppTheme.textDark))),
          const Spacer(),

          SizedBox(height: 54, child: ElevatedButton.icon(
            onPressed: _generating ? null : _generate,
            icon: _generating
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Icon(Icons.picture_as_pdf),
            label: Text(_generating ? 'Generating...' : 'Generate & Share PDF'))),
          const SizedBox(height: 20),
        ])),
    );
  }

  Widget _item(IconData icon, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(children: [
      Icon(icon, size: 18, color: AppTheme.primary),
      const SizedBox(width: 10),
      Text(text, style: const TextStyle(fontSize: 14)),
    ]));

  Widget _stat(String value, String label) => Column(children: [
    Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.primary)),
    Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textBody)),
  ]);
}
