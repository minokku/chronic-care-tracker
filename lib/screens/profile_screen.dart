import "dart:io";
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../providers.dart';
import '../models/user_profile.dart';
import '../services/auth_service.dart';
import '../services/biometric_service.dart';
import "../services/photo_service.dart";
import '../services/sync_service.dart';
import '../theme.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});
  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _unlocked = false;
  final _nameCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _diagCtrl = TextEditingController();
  final _allerCtrl = TextEditingController();
  final _docNameCtrl = TextEditingController();
  final _docPhoneCtrl = TextEditingController();
  final _emergCtrl = TextEditingController();
  String? _gender, _bloodType;
  bool _bioAvailable = false, _bioEnabled = false, _saving = false;

  @override
  void initState() { super.initState(); _load(); _loadBio(); _checkBiometricLock(); }

  Future<void> _checkBiometricLock() async {
    final bio = BiometricService();
    if (await bio.isBiometricEnabled() && await bio.isAvailable()) {
      final ok = await bio.authenticate(reason: 'Verify to access profile');
      if (mounted) setState(() => _unlocked = ok);
    } else {
      if (mounted) setState(() => _unlocked = true);
    }
  }

  void _load() {
    final p = ref.read(profileProvider);
    if (p != null) {
      _nameCtrl.text = p.name; _ageCtrl.text = p.age?.toString() ?? '';
      _gender = p.gender; _diagCtrl.text = p.diagnoses ?? '';
      _allerCtrl.text = p.allergies ?? ''; _docNameCtrl.text = p.doctorName ?? '';
      _docPhoneCtrl.text = p.doctorPhone ?? ''; _emergCtrl.text = p.emergencyContact ?? '';
      _bloodType = p.bloodType;
    }
  }

  Future<void> _loadBio() async {
    final bio = BiometricService();
    final a = await bio.isAvailable(); final e = await bio.isBiometricEnabled();
    if (mounted) setState(() { _bioAvailable = a; _bioEnabled = e; });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final uid = AuthService().currentUser?.uid ?? '';
    await ref.read(profileProvider.notifier).save(UserProfile(
      uid: uid, name: _nameCtrl.text.trim(),
      age: int.tryParse(_ageCtrl.text.trim()), gender: _gender,
      diagnoses: _diagCtrl.text.trim().isEmpty ? null : _diagCtrl.text.trim(),
      allergies: _allerCtrl.text.trim().isEmpty ? null : _allerCtrl.text.trim(),
      doctorName: _docNameCtrl.text.trim().isEmpty ? null : _docNameCtrl.text.trim(),
      doctorPhone: _docPhoneCtrl.text.trim().isEmpty ? null : _docPhoneCtrl.text.trim(),
      emergencyContact: _emergCtrl.text.trim().isEmpty ? null : _emergCtrl.text.trim(),
      bloodType: _bloodType));
    if (mounted) {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile saved'), backgroundColor: AppTheme.success));
    }
  }

  @override
  void dispose() {
    for (final c in [_nameCtrl, _ageCtrl, _diagCtrl, _allerCtrl, _docNameCtrl, _docPhoneCtrl, _emergCtrl]) c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_unlocked) {
      return Scaffold(
        backgroundColor: AppTheme.surface,
        appBar: AppBar(title: const Text('Profile'), backgroundColor: AppTheme.card),
        body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(width: 80, height: 80,
            decoration: BoxDecoration(color: AppTheme.primaryFaint, shape: BoxShape.circle),
            child: const Icon(Icons.lock_rounded, size: 36, color: AppTheme.primary)),
          const SizedBox(height: 20),
          const Text('Profile Locked', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
          const SizedBox(height: 8),
          const Text('Verify your identity to access', style: TextStyle(fontSize: 14, color: AppTheme.textMuted)),
          const SizedBox(height: 28),
          ElevatedButton.icon(
            onPressed: _checkBiometricLock,
            icon: const Icon(Icons.fingerprint),
            label: const Text('Unlock'),
          ),
        ])),
      );
    }

    final email = AuthService().currentUser?.email ?? 'Guest';
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(title: const Text('Profile'), backgroundColor: AppTheme.card,
        actions: [
          TextButton(onPressed: _saving ? null : _save,
            child: _saving ? const SizedBox(width: 18, height: 18,
              child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Save')),
        ]),
      body: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 100), child: Form(key: _formKey,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Avatar with photo
          Center(child: Column(children: [
            GestureDetector(
              onTap: () async {
                final photo = PhotoService();
                final path = await photo.pickAndSavePhoto();
                if (path != null) {
                  final p = ref.read(profileProvider);
                  if (p != null) await ref.read(profileProvider.notifier).save(p.copyWith(photoPath: path));
                  setState(() {});
                }
              },
              child: Stack(children: [
                _buildAvatar(),
                Positioned(right: 0, bottom: 0,
                  child: Container(width: 28, height: 28,
                    decoration: BoxDecoration(color: AppTheme.primary, shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2)),
                    child: const Icon(Icons.camera_alt, size: 14, color: Colors.white))),
              ])),
            const SizedBox(height: 8),
            Text(email, style: const TextStyle(fontSize: 13, color: AppTheme.textMuted)),
          ])),
          const SizedBox(height: 28),

          _section('Personal'),
          _field('Full Name', _nameCtrl, Icons.person_outlined, validator: (v) => v!.isEmpty ? 'Required' : null),
          Row(children: [
            Expanded(child: _field('Age', _ageCtrl, Icons.cake_outlined, keyboard: TextInputType.number)),
            const SizedBox(width: 12),
            Expanded(child: _dropdown('Gender', _gender, ['Male', 'Female', 'Other'],
              (v) => setState(() => _gender = v))),
          ]),
          _dropdown('Blood Type', _bloodType, ['A+','A-','B+','B-','AB+','AB-','O+','O-'],
            (v) => setState(() => _bloodType = v)),
          const SizedBox(height: 20),

          _section('Medical'),
          _field('Diagnoses', _diagCtrl, Icons.medical_information_outlined, hint: 'e.g. Type 2 Diabetes', lines: 2),
          _field('Allergies', _allerCtrl, Icons.warning_amber_rounded, hint: 'e.g. Penicillin', lines: 2),
          const SizedBox(height: 20),

          _section('Contacts'),
          _field('Doctor Name', _docNameCtrl, Icons.local_hospital_outlined),
          _field('Doctor Phone', _docPhoneCtrl, Icons.phone_outlined, keyboard: TextInputType.phone),
          _field('Emergency Contact', _emergCtrl, Icons.emergency_outlined, keyboard: TextInputType.phone),
          const SizedBox(height: 20),

          _section('Security'),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(color: AppTheme.card, borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.divider)),
            child: SwitchListTile(
              title: const Text('Biometric login', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              subtitle: Text(_bioAvailable ? 'Fingerprint or Face ID' : 'Not available',
                style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
              value: _bioEnabled, activeColor: AppTheme.primary,
              secondary: Container(width: 36, height: 36,
                decoration: BoxDecoration(color: AppTheme.primaryFaint, borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.fingerprint, color: AppTheme.primary, size: 20)),
              onChanged: !_bioAvailable ? null : (v) async {
                final bio = BiometricService();
                if (v && !await bio.authenticate(reason: 'Confirm')) return;
                await bio.setBiometricEnabled(v);
                setState(() => _bioEnabled = v);
              })),
          const SizedBox(height: 32),

          // Logout
          SizedBox(width: double.infinity, height: 50, child: OutlinedButton.icon(
            onPressed: () async {
              final confirm = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
                title: const Text('Logout'), content: const Text('Sync before logout?'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Just logout')),
                  ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sync & logout')),
                ]));
              if (confirm == null) return;
              if (confirm) await SyncService().pushChanges();
              await AuthService().signOut();
              if (mounted) context.go('/login');
            },
            icon: const Icon(Icons.logout_rounded, color: AppTheme.error),
            label: const Text('Logout', style: TextStyle(color: AppTheme.error)),
            style: OutlinedButton.styleFrom(side: const BorderSide(color: AppTheme.error),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))))),
        ]))),
    );
  }

  Widget _buildAvatar() {
    final p = ref.watch(profileProvider);
    if (p?.photoPath != null && File(p!.photoPath!).existsSync()) {
      return Container(width: 84, height: 84,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(24),
          image: DecorationImage(image: FileImage(File(p.photoPath!)), fit: BoxFit.cover),
          border: Border.all(color: AppTheme.primary.withOpacity(0.3), width: 2)));
    }
    return Container(width: 84, height: 84,
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [AppTheme.primary, AppTheme.primaryLight]),
        borderRadius: BorderRadius.circular(24)),
      child: Center(child: Text(
        _nameCtrl.text.isNotEmpty ? _nameCtrl.text[0].toUpperCase() : '?',
        style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: Colors.white))));
  }

  Widget _section(String t) => Padding(padding: const EdgeInsets.only(bottom: 12),
    child: Text(t, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.primary)));

  Widget _field(String label, TextEditingController ctrl, IconData icon,
    {String? hint, int lines = 1, TextInputType? keyboard, String? Function(String?)? validator}) =>
    Padding(padding: const EdgeInsets.only(bottom: 14), child: TextFormField(
      controller: ctrl, maxLines: lines, keyboardType: keyboard, validator: validator,
      decoration: InputDecoration(labelText: label, hintText: hint,
        prefixIcon: Icon(icon, size: 20, color: AppTheme.textMuted))));

  Widget _dropdown(String label, String? value, List<String> items, ValueChanged<String?> onChanged) =>
    Padding(padding: const EdgeInsets.only(bottom: 14), child: DropdownButtonFormField<String>(
      value: value, onChanged: onChanged,
      decoration: InputDecoration(labelText: label),
      items: items.map((v) => DropdownMenuItem(value: v, child: Text(v))).toList()));
}
