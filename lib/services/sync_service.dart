import 'package:connectivity_plus/connectivity_plus.dart';
import 'auth_service.dart';
import 'med_service.dart';
import 'health_metrics_service.dart';
import 'profile_service.dart';
import 'symptom_service.dart';

enum SyncStatus { idle, syncing, success, error, offline }

class SyncService {
  final AuthService _auth = AuthService();
  final MedService _medService = MedService();
  final HealthMetricsService _metricsService = HealthMetricsService();
  final ProfileService _profileService = ProfileService();
  final SymptomService _symptomService = SymptomService();

  Future<bool> isOnline() async {
    final result = await Connectivity().checkConnectivity();
    return result != ConnectivityResult.none;
  }

  Future<SyncStatus> syncAll() async {
    final user = _auth.currentUser;
    if (user == null) return SyncStatus.error;
    if (!await isOnline()) return SyncStatus.offline;
    try {
      await _medService.syncToFirestore(user.uid);
      await _metricsService.syncToFirestore(user.uid);
      await _symptomService.syncToFirestore(user.uid);
      final profile = _profileService.getLocal();
      if (profile != null) await _profileService.saveToFirestore(profile);
      await _medService.fetchFromFirestore(user.uid);
      await _metricsService.fetchFromFirestore(user.uid);
      await _symptomService.fetchFromFirestore(user.uid);
      await _profileService.fetchFromFirestore(user.uid);
      return SyncStatus.success;
    } catch (e) { return SyncStatus.error; }
  }

  Future<SyncStatus> pullChanges() async {
    final user = _auth.currentUser;
    if (user == null) return SyncStatus.error;
    if (!await isOnline()) return SyncStatus.offline;
    try {
      await _medService.fetchFromFirestore(user.uid);
      await _metricsService.fetchFromFirestore(user.uid);
      await _symptomService.fetchFromFirestore(user.uid);
      return SyncStatus.success;
    } catch (_) { return SyncStatus.error; }
  }

  Future<SyncStatus> pushChanges() async {
    final user = _auth.currentUser;
    if (user == null) return SyncStatus.error;
    if (!await isOnline()) return SyncStatus.offline;
    try {
      await _medService.syncToFirestore(user.uid);
      await _metricsService.syncToFirestore(user.uid);
      await _symptomService.syncToFirestore(user.uid);
      return SyncStatus.success;
    } catch (_) { return SyncStatus.error; }
  }
}
