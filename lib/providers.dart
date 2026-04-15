import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'models/medication.dart';
import 'models/health_metric.dart';
import 'models/user_profile.dart';
import 'models/symptom_entry.dart';
import 'services/auth_service.dart';
import 'services/med_service.dart';
import 'services/health_metrics_service.dart';
import 'services/profile_service.dart';
import 'services/symptom_service.dart';
import 'services/sync_service.dart';
import 'services/biometric_service.dart';
import 'services/interaction_service.dart';
import 'services/water_service.dart';
import 'services/step_service.dart';
import 'services/photo_service.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());
final medServiceProvider = Provider<MedService>((ref) => MedService());
final healthMetricsServiceProvider = Provider<HealthMetricsService>((ref) => HealthMetricsService());
final profileServiceProvider = Provider<ProfileService>((ref) => ProfileService());
final symptomServiceProvider = Provider<SymptomService>((ref) => SymptomService());
final syncServiceProvider = Provider<SyncService>((ref) => SyncService());
final biometricServiceProvider = Provider<BiometricService>((ref) => BiometricService());
final interactionServiceProvider = Provider<InteractionService>((ref) => InteractionService());
final waterServiceProvider = Provider<WaterService>((ref) => WaterService());
final stepServiceProvider = Provider<StepService>((ref) => StepService());
final photoServiceProvider = Provider<PhotoService>((ref) => PhotoService());

final authStateProvider = StreamProvider<User?>((ref) => ref.watch(authServiceProvider).authStateChanges());

final medsProvider = StateNotifierProvider<MedsNotifier, List<Medication>>((ref) =>
  MedsNotifier(ref.read(medServiceProvider)));
class MedsNotifier extends StateNotifier<List<Medication>> {
  final MedService _s;
  MedsNotifier(this._s) : super([]) { refresh(); }
  void refresh() { state = _s.getAllLocal(); }
  Future<void> add(Medication m) async { await _s.addLocal(m); refresh(); }
  Future<void> update(Medication m) async { await _s.updateLocal(m); refresh(); }
  Future<void> remove(String id) async { await _s.removeLocal(id); refresh(); }
  Future<void> recordTake(String id, bool v, {bool? isLate}) async {
    final med = _s.getById(id);
    if (med == null) return;
    final updated = med.recordEvent(v, isLate: isLate);
    await _s.updateLocal(updated);
    refresh();
  }
}

final healthMetricsProvider = StateNotifierProvider<HealthMetricsNotifier, List<HealthMetric>>((ref) =>
  HealthMetricsNotifier(ref.read(healthMetricsServiceProvider)));
class HealthMetricsNotifier extends StateNotifier<List<HealthMetric>> {
  final HealthMetricsService _s;
  HealthMetricsNotifier(this._s) : super([]) { refresh(); }
  void refresh() { state = _s.getAllLocal(); }
  Future<void> add(HealthMetric m) async { await _s.addLocal(m); refresh(); }
  Future<void> remove(String id) async { await _s.removeLocal(id); refresh(); }
}

final symptomsProvider = StateNotifierProvider<SymptomsNotifier, List<SymptomEntry>>((ref) =>
  SymptomsNotifier(ref.read(symptomServiceProvider)));
class SymptomsNotifier extends StateNotifier<List<SymptomEntry>> {
  final SymptomService _s;
  SymptomsNotifier(this._s) : super([]) { refresh(); }
  void refresh() { state = _s.getAllLocal(); }
  Future<void> add(SymptomEntry e) async { await _s.addLocal(e); refresh(); }
  Future<void> remove(String id) async { await _s.removeLocal(id); refresh(); }
}

final profileProvider = StateNotifierProvider<ProfileNotifier, UserProfile?>((ref) =>
  ProfileNotifier(ref.read(profileServiceProvider)));
class ProfileNotifier extends StateNotifier<UserProfile?> {
  final ProfileService _s;
  ProfileNotifier(this._s) : super(null) { load(); }
  void load() { state = _s.getLocal(); }
  Future<void> save(UserProfile p) async { await _s.save(p); state = p; }
}

final waterIntakeProvider = StateProvider<int>((ref) => ref.read(waterServiceProvider).getTodayIntake());
final stepCountProvider = StateProvider<int>((ref) => ref.read(stepServiceProvider).getTodaySteps());
final syncStatusProvider = StateProvider<SyncStatus>((ref) => SyncStatus.idle);
