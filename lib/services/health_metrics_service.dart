import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../models/health_metric.dart';

class HealthMetricsService {
  static const String boxName = 'health_metrics_box';
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = const Uuid();
  Box get _box => Hive.box(boxName);

  List<HealthMetric> getAllLocal() => _box.values.map((e) =>
    HealthMetric.fromJson(Map<String, dynamic>.from(e as Map))).toList()
    ..sort((a, b) => b.date.compareTo(a.date));

  List<HealthMetric> getByType(String type) =>
    getAllLocal().where((m) => m.type == type).toList();

  Future<void> addLocal(HealthMetric metric) async =>
    await _box.put(metric.id, metric.toJson());

  Future<void> removeLocal(String id) async => await _box.delete(id);

  Future<void> syncToFirestore(String uid) async {
    final batch = _firestore.batch();
    final col = _firestore.collection('users').doc(uid).collection('health_metrics');
    for (final key in _box.keys) {
      batch.set(col.doc(key.toString()),
        Map<String, dynamic>.from(_box.get(key) as Map), SetOptions(merge: true));
    }
    await batch.commit();
  }

  /// MERGE: only add remote records that don't exist locally
  Future<void> fetchFromFirestore(String uid) async {
    final snap = await _firestore
        .collection('users').doc(uid).collection('health_metrics').get();
    for (final doc in snap.docs) {
      if (!_box.containsKey(doc.id)) {
        await _box.put(doc.id, doc.data());
      }
    }
  }

  HealthMetric createMetric({required String type, required String value,
    String? unit, String? notes}) => HealthMetric(
    id: _uuid.v4(), type: type, value: value,
    unit: unit ?? HealthMetric.defaultUnit(type), notes: notes, date: DateTime.now());
}
