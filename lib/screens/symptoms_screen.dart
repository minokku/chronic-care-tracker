import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers.dart';
import '../models/symptom_entry.dart';
import '../theme.dart';

class SymptomsScreen extends ConsumerStatefulWidget {
  const SymptomsScreen({super.key});
  @override
  ConsumerState<SymptomsScreen> createState() => _SymptomsScreenState();
}

class _SymptomsScreenState extends ConsumerState<SymptomsScreen> {
  void _showAddSheet() {
    int mood = 3;
    final selected = <String>{};
    int painLevel = 0;
    final notesCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => StatefulBuilder(builder: (ctx, setSheet) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(child: Container(width: 40, height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(color: AppTheme.divider, borderRadius: BorderRadius.circular(2)))),
                const Text('How are you feeling?',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
                const SizedBox(height: 20),

                // Mood
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: List.generate(5, (i) => GestureDetector(
                    onTap: () => setSheet(() => mood = i + 1),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: mood == i + 1 ? AppTheme.primary.withOpacity(0.1) : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: mood == i + 1 ? Border.all(color: AppTheme.primary, width: 2) : null,
                      ),
                      child: Column(children: [
                        Text(SymptomEntry.moodEmojis[i], style: const TextStyle(fontSize: 28)),
                        const SizedBox(height: 4),
                        Text(SymptomEntry.moodLabels[i],
                          style: TextStyle(
                            fontSize: 11,
                            color: mood == i + 1 ? AppTheme.primary : AppTheme.textBody,
                            fontWeight: mood == i + 1 ? FontWeight.w700 : FontWeight.w500,
                          )),
                      ]),
                    ),
                  )),
                ),
                const SizedBox(height: 20),

                // Symptoms
                const Text('Symptoms',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: AppTheme.textDark)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8, runSpacing: 8,
                  children: SymptomEntry.commonSymptoms.map((s) {
                    final isSelected = selected.contains(s);
                    return GestureDetector(
                      onTap: () => setSheet(() => isSelected ? selected.remove(s) : selected.add(s)),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? AppTheme.primary : AppTheme.inputBg,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(s,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: isSelected ? Colors.white : AppTheme.textDark,
                          )),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),

                // Pain
                Row(children: [
                  const Text('Pain level: ',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppTheme.textDark)),
                  Text('$painLevel/10',
                    style: TextStyle(
                      color: painLevel > 6 ? AppTheme.error : AppTheme.primary,
                      fontWeight: FontWeight.w700, fontSize: 16,
                    )),
                ]),
                SliderTheme(
                  data: SliderThemeData(
                    activeTrackColor: painLevel > 6 ? AppTheme.error : AppTheme.primary,
                    thumbColor: painLevel > 6 ? AppTheme.error : AppTheme.primary,
                    inactiveTrackColor: AppTheme.divider,
                  ),
                  child: Slider(
                    value: painLevel.toDouble(), min: 0, max: 10, divisions: 10,
                    onChanged: (v) => setSheet(() => painLevel = v.round()),
                  ),
                ),
                const SizedBox(height: 8),

                TextFormField(
                  controller: notesCtrl, maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Notes (optional)',
                    hintText: 'Any additional details...',
                  ),
                ),
                const SizedBox(height: 20),

                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      final entry = ref.read(symptomServiceProvider).createEntry(
                        mood: mood,
                        symptoms: selected.toList(),
                        notes: notesCtrl.text.trim().isEmpty ? null : notesCtrl.text.trim(),
                        painLevel: painLevel > 0 ? painLevel : null,
                      );
                      ref.read(symptomsProvider.notifier).add(entry);
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Entry saved'), backgroundColor: AppTheme.success));
                    },
                    child: const Text('Save Entry'),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final entries = ref.watch(symptomsProvider);

    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(title: const Text('Symptom Journal'), backgroundColor: AppTheme.card),
      body: entries.isEmpty
          ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(Icons.mood, size: 56, color: AppTheme.textHint),
              const SizedBox(height: 16),
              const Text('No journal entries yet',
                style: TextStyle(fontSize: 16, color: AppTheme.textMuted)),
              const SizedBox(height: 4),
              const Text('Tap + to log how you feel',
                style: TextStyle(fontSize: 13, color: AppTheme.textMuted)),
            ]))
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 80, top: 8),
              itemCount: entries.length,
              itemBuilder: (ctx, i) {
                final e = entries[i];
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppTheme.card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.divider),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(children: [
                            Text(SymptomEntry.moodEmojis[e.mood - 1],
                              style: const TextStyle(fontSize: 28)),
                            const SizedBox(width: 12),
                            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(SymptomEntry.moodLabels[e.mood - 1],
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                  color: AppTheme.textDark,
                                )),
                              Text(
                                DateFormat('MMM d, yyyy — HH:mm').format(e.date),
                                style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                              ),
                            ]),
                          ]),
                          if (e.painLevel != null)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: (e.painLevel! > 6 ? AppTheme.error : AppTheme.primary)
                                    .withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'Pain ${e.painLevel}/10',
                                style: TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.w700,
                                  color: e.painLevel! > 6 ? AppTheme.error : AppTheme.primary,
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (e.symptoms.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Wrap(spacing: 6, runSpacing: 6, children: e.symptoms.map((s) =>
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppTheme.primarySurface,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(s,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.primaryDark,
                                fontWeight: FontWeight.w500,
                              )),
                          ),
                        ).toList()),
                      ],
                      if (e.notes != null && e.notes!.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(e.notes!,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppTheme.textBody,
                            fontStyle: FontStyle.italic,
                            height: 1.4,
                          )),
                      ],
                    ],
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddSheet,
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }
}
