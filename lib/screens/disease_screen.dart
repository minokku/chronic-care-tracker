import 'package:flutter/material.dart';
import '../data/disease_database.dart';
import '../theme.dart';

class DiseaseScreen extends StatefulWidget {
  const DiseaseScreen({super.key});
  @override
  State<DiseaseScreen> createState() => _DiseaseScreenState();
}

class _DiseaseScreenState extends State<DiseaseScreen> {
  String _search = '';
  String? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final cats = DiseaseDatabase.categories;
    final results = _search.isNotEmpty
        ? DiseaseDatabase.search(_search)
        : _selectedCategory != null
            ? DiseaseDatabase.byCategory(_selectedCategory!)
            : DiseaseDatabase.diseases;

    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(title: const Text('Disease Encyclopedia'), backgroundColor: AppTheme.card),
      body: Column(children: [
        // Search bar
        Padding(padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
          child: TextField(
            onChanged: (v) => setState(() => _search = v),
            decoration: InputDecoration(
              hintText: 'Search diseases, symptoms, medications...',
              prefixIcon: const Icon(Icons.search, size: 20, color: AppTheme.textMuted),
              suffixIcon: _search.isNotEmpty ? IconButton(
                icon: const Icon(Icons.clear, size: 18), onPressed: () => setState(() => _search = '')) : null,
            ))),

        // Category chips
        SingleChildScrollView(scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(children: [
            Padding(padding: const EdgeInsets.only(right: 8),
              child: FilterChip(label: const Text('All'), selected: _selectedCategory == null,
                onSelected: (_) => setState(() => _selectedCategory = null))),
            ...cats.map((c) => Padding(padding: const EdgeInsets.only(right: 8),
              child: FilterChip(label: Text(c), selected: _selectedCategory == c,
                onSelected: (_) => setState(() => _selectedCategory = _selectedCategory == c ? null : c)))),
          ])),
        const Divider(height: 1),

        // Results
        Expanded(child: results.isEmpty
          ? const Center(child: Text('No results found', style: TextStyle(color: AppTheme.textMuted)))
          : ListView.builder(padding: const EdgeInsets.only(bottom: 20), itemCount: results.length,
              itemBuilder: (ctx, i) {
                final d = results[i];
                return _DiseaseCard(disease: d, onTap: () => _showDetail(d));
              })),
      ]),
    );
  }

  void _showDetail(DiseaseInfo d) {
    showModalBottomSheet(context: context, isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.85, minChildSize: 0.5, maxChildSize: 0.95,
        expand: false,
        builder: (ctx, scroll) => SingleChildScrollView(controller: scroll,
          padding: const EdgeInsets.all(24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Center(child: Container(width: 40, height: 4, margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(color: AppTheme.divider, borderRadius: BorderRadius.circular(2)))),

            // Category badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(color: AppTheme.primarySurface, borderRadius: BorderRadius.circular(12)),
              child: Text(d.category, style: const TextStyle(fontSize: 12, color: AppTheme.primaryDark, fontWeight: FontWeight.w600))),
            const SizedBox(height: 12),

            Text(d.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
            Text(d.nameRu, style: const TextStyle(fontSize: 15, color: AppTheme.textMuted)),
            const SizedBox(height: 16),
            Text(d.description, style: const TextStyle(fontSize: 15, color: AppTheme.textBody, height: 1.6)),
            const SizedBox(height: 24),

            // Symptoms
            const Text('Common Symptoms', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, children: d.symptoms.map((s) =>
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: AppTheme.error.withOpacity(0.08), borderRadius: BorderRadius.circular(12)),
                child: Text(s, style: TextStyle(fontSize: 13, color: AppTheme.error.withOpacity(0.9))))).toList()),
            const SizedBox(height: 24),

            // Medications
            const Text('Common Medications', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            ...d.commonMedications.map((m) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(color: AppTheme.primaryFaint, borderRadius: BorderRadius.circular(12)),
              child: Row(children: [
                const Icon(Icons.medication_rounded, size: 18, color: AppTheme.primary),
                const SizedBox(width: 10),
                Text(m, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
              ]))),

            // Advice
            if (d.advice != null) ...[
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppTheme.infoSurface, borderRadius: BorderRadius.circular(16)),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Icon(Icons.lightbulb_outline, color: AppTheme.info, size: 20),
                  const SizedBox(width: 12),
                  Expanded(child: Text(d.advice!, style: const TextStyle(fontSize: 14, color: AppTheme.textBody, height: 1.5))),
                ])),
            ],
            const SizedBox(height: 40),
          ])),
      ));
  }
}

class _DiseaseCard extends StatelessWidget {
  final DiseaseInfo disease;
  final VoidCallback onTap;
  const _DiseaseCard({required this.disease, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      decoration: BoxDecoration(color: AppTheme.card, borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.divider)),
      child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(16),
        child: Padding(padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(width: 40, height: 40,
                decoration: BoxDecoration(color: AppTheme.primaryFaint, borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.medical_information_outlined, color: AppTheme.primary, size: 20)),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(disease.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                Text(disease.nameRu, style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
              ])),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: AppTheme.primarySurface, borderRadius: BorderRadius.circular(8)),
                child: Text(disease.category, style: const TextStyle(fontSize: 11, color: AppTheme.primaryDark, fontWeight: FontWeight.w500))),
            ]),
            const SizedBox(height: 10),
            Text(disease.description, maxLines: 2, overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, color: AppTheme.textBody)),
            const SizedBox(height: 8),
            Wrap(spacing: 6, children: disease.commonMedications.take(3).map((m) =>
              Text(m, style: TextStyle(fontSize: 12, color: AppTheme.primary.withOpacity(0.8)))).toList()),
          ]))),
    );
  }
}
