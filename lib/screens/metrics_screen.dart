import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers.dart';
import '../models/health_metric.dart';
import '../theme.dart';

class MetricsScreen extends ConsumerStatefulWidget {
  const MetricsScreen({super.key});
  @override
  ConsumerState<MetricsScreen> createState() => _MetricsScreenState();
}

class _MetricsScreenState extends ConsumerState<MetricsScreen> {
  String? _filterType;

  void _showAddSheet() {
    String selectedType = HealthMetric.availableTypes.first;
    final valueCtrl = TextEditingController();
    final notesCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheet) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40, height: 4,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: AppTheme.divider,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const Text(
                    'Add Health Metric',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: HealthMetric.availableTypes.map((t) {
                      final isSelected = t == selectedType;
                      return GestureDetector(
                        onTap: () => setSheet(() => selectedType = t),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected ? AppTheme.primary : AppTheme.primaryFaint,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            _typeLabel(t),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isSelected ? Colors.white : AppTheme.primary,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: valueCtrl,
                    keyboardType: TextInputType.text,
                    decoration: InputDecoration(
                      labelText: 'Value',
                      suffixText: HealthMetric.defaultUnit(selectedType),
                      hintText: _hintFor(selectedType),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: notesCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Notes (optional)',
                      hintText: 'e.g. after meal, resting',
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        if (valueCtrl.text.trim().isEmpty) return;
                        final svc = ref.read(healthMetricsServiceProvider);
                        final metric = svc.createMetric(
                          type: selectedType,
                          value: valueCtrl.text.trim(),
                          notes: notesCtrl.text.trim().isEmpty
                              ? null
                              : notesCtrl.text.trim(),
                        );
                        ref.read(healthMetricsProvider.notifier).add(metric);
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Metric saved'),
                            backgroundColor: AppTheme.success,
                          ),
                        );
                      },
                      child: const Text('Save Metric'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  String _typeLabel(String t) {
    const m = {
      'blood_pressure': 'Blood Pressure',
      'heart_rate': 'Heart Rate',
      'glucose': 'Glucose',
      'weight': 'Weight',
      'temperature': 'Temperature',
      'oxygen': 'SpO2',
    };
    return m[t] ?? t;
  }

  String _hintFor(String t) {
    const m = {
      'blood_pressure': '120/80',
      'heart_rate': '72',
      'glucose': '95',
      'weight': '70.5',
      'temperature': '36.6',
      'oxygen': '98',
    };
    return m[t] ?? '';
  }

  IconData _iconFor(String t) {
    const m = {
      'blood_pressure': Icons.speed,
      'heart_rate': Icons.favorite,
      'glucose': Icons.bloodtype,
      'weight': Icons.monitor_weight,
      'temperature': Icons.thermostat,
      'oxygen': Icons.air,
    };
    return m[t] ?? Icons.analytics;
  }

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(healthMetricsProvider);
    final filtered = _filterType != null
        ? all.where((m) => m.type == _filterType).toList()
        : all;

    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: const Text('Health Metrics'),
        backgroundColor: AppTheme.card,
      ),
      body: Column(
        children: [
          // Filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                _filterChip('All', _filterType == null, () {
                  setState(() => _filterType = null);
                }),
                const SizedBox(width: 8),
                ...HealthMetric.availableTypes.map((t) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _filterChip(_typeLabel(t), _filterType == t, () {
                    setState(() {
                      _filterType = _filterType == t ? null : t;
                    });
                  }),
                )),
              ],
            ),
          ),
          const Divider(height: 1),
          // List
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.favorite_outline, size: 56,
                            color: AppTheme.textHint),
                        const SizedBox(height: 16),
                        const Text('No metrics recorded',
                            style: TextStyle(fontSize: 16, color: AppTheme.textMuted)),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 80, top: 8),
                    itemCount: filtered.length,
                    itemBuilder: (ctx, i) {
                      final m = filtered[i];
                      return Container(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.card,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppTheme.divider),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 4),
                          leading: Container(
                            width: 40, height: 40,
                            decoration: BoxDecoration(
                              color: AppTheme.primaryFaint,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(_iconFor(m.type),
                                color: AppTheme.primary, size: 20),
                          ),
                          title: Text(m.displayType,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600, fontSize: 14)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                DateFormat('yyyy-MM-dd HH:mm').format(m.date),
                                style: const TextStyle(
                                    fontSize: 12, color: AppTheme.textMuted),
                              ),
                              if (m.notes != null && m.notes!.isNotEmpty)
                                Text(m.notes!,
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color: AppTheme.textBody,
                                        fontStyle: FontStyle.italic)),
                            ],
                          ),
                          trailing: Text(
                            m.displayValue,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.primary,
                            ),
                          ),
                          onLongPress: () {
                            showDialog(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Delete this metric?'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(ctx),
                                    child: const Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.pop(ctx);
                                      ref.read(healthMetricsProvider.notifier)
                                          .remove(m.id);
                                    },
                                    style: TextButton.styleFrom(
                                        foregroundColor: AppTheme.error),
                                    child: const Text('Delete'),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddSheet,
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }

  Widget _filterChip(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primary : AppTheme.primaryFaint,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppTheme.primary,
          ),
        ),
      ),
    );
  }
}
