import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers.dart';
import '../services/caregiver_service.dart';
import '../services/auth_service.dart';
import '../theme.dart';

class CaregiverScreen extends ConsumerStatefulWidget {
  const CaregiverScreen({super.key});
  @override
  ConsumerState<CaregiverScreen> createState() => _CaregiverScreenState();
}

class _CaregiverScreenState extends ConsumerState<CaregiverScreen> with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final _codeCtrl = TextEditingController();
  String? _shareCode;
  bool _publishing = false, _loading = false;
  Map<String, dynamic>? _patientData;

  @override
  void initState() { super.initState(); _tabCtrl = TabController(length: 2, vsync: this); }
  @override
  void dispose() { _tabCtrl.dispose(); _codeCtrl.dispose(); super.dispose(); }

  Future<void> _publishData() async {
    setState(() => _publishing = true);
    try {
      final caregiver = CaregiverService();
      final code = caregiver.generateCode();
      final profile = ref.read(profileProvider);
      final meds = ref.read(medsProvider);
      final uid = AuthService().currentUser?.uid ?? '';
      await caregiver.publishPatientData(
        code: code, patientUid: uid, patientName: profile?.name ?? 'Patient', meds: meds);
      setState(() => _shareCode = code);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: AppTheme.error));
    } finally { if (mounted) setState(() => _publishing = false); }
  }

  Future<void> _fetchPatient() async {
    if (_codeCtrl.text.trim().length != 6) return;
    setState(() => _loading = true);
    try {
      final data = await CaregiverService().fetchPatientData(_codeCtrl.text.trim());
      setState(() => _patientData = data);
      if (data == null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Code not found'), backgroundColor: AppTheme.warning));
      }
    } catch (_) {} finally { if (mounted) setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Caregiver'),
        bottom: TabBar(controller: _tabCtrl, indicatorColor: Colors.white, labelColor: Colors.white,
          tabs: const [Tab(text: 'I am a patient'), Tab(text: 'I am a caregiver')])),
      body: TabBarView(controller: _tabCtrl, children: [
        // Patient tab
        Padding(padding: const EdgeInsets.all(20), child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(children: [
              const Icon(Icons.share, size: 48, color: AppTheme.primary),
              const SizedBox(height: 16),
              const Text('Share your data', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Text('Generate a code for your caregiver to monitor your medications.',
                textAlign: TextAlign.center, style: TextStyle(color: AppTheme.textBody, fontSize: 14)),
              const SizedBox(height: 20),
              if (_shareCode != null) ...[
                Container(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  decoration: BoxDecoration(color: AppTheme.primarySurface, borderRadius: BorderRadius.circular(12)),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(_shareCode!, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 6, color: AppTheme.primaryDark)),
                    const SizedBox(width: 12),
                    IconButton(icon: const Icon(Icons.copy, color: AppTheme.primary),
                      onPressed: () { Clipboard.setData(ClipboardData(text: _shareCode!));
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Code copied'))); }),
                  ])),
                const SizedBox(height: 12),
                const Text('Share this code with your caregiver', style: TextStyle(fontSize: 13, color: AppTheme.textBody)),
              ] else
                ElevatedButton.icon(onPressed: _publishing ? null : _publishData,
                  icon: _publishing ? const SizedBox(width: 20, height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.vpn_key),
                  label: const Text('Generate Code')),
            ]))),
          ])),

        // Caregiver tab
        Padding(padding: const EdgeInsets.all(20), child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Card(child: Padding(padding: const EdgeInsets.all(20), child: Column(children: [
              const Icon(Icons.people_alt, size: 48, color: AppTheme.primary),
              const SizedBox(height: 16),
              const Text('Monitor a patient', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              TextFormField(controller: _codeCtrl, textCapitalization: TextCapitalization.characters,
                maxLength: 6, textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 24, letterSpacing: 6, fontWeight: FontWeight.bold),
                decoration: const InputDecoration(labelText: 'Enter patient code', counterText: '')),
              const SizedBox(height: 16),
              ElevatedButton.icon(onPressed: _loading ? null : _fetchPatient,
                icon: _loading ? const SizedBox(width: 20, height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.search),
                label: const Text('View Patient Data')),
            ]))),
            if (_patientData != null) ...[
              const SizedBox(height: 16),
              Card(child: Padding(padding: const EdgeInsets.all(16), child: Column(
                crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(_patientData!['patientName'] ?? 'Patient',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const Divider(),
                  ...((_patientData!['medications'] as List?)?.map((m) => ListTile(
                    dense: true,
                    leading: Icon(m['taken'] == true ? Icons.check_circle : Icons.circle_outlined,
                      color: m['taken'] == true ? AppTheme.success : AppTheme.textHint, size: 20),
                    title: Text(m['name'] ?? ''),
                    subtitle: Text('${m['dosage']} • ${m['schedule']}', style: const TextStyle(fontSize: 12)),
                    trailing: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      if (m['streak'] != null && m['streak'] > 0)
                        Row(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(Icons.local_fire_department, size: 14, color: Colors.orange),
                          Text(' ${m['streak']}d', style: const TextStyle(fontSize: 12, color: Colors.orange)),
                        ]),
                      if (m['needsRefill'] == true)
                        Text('Refill!', style: TextStyle(fontSize: 11, color: AppTheme.error, fontWeight: FontWeight.w600)),
                    ]),
                  )) ?? []),
                ]))),
            ],
          ])),
      ]),
    );
  }
}
