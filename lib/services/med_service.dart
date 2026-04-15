import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../models/medication.dart';

class MedService {
  static const String boxName = 'medications_box';
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = const Uuid();
  Box get _box => Hive.box(boxName);

  List<Medication> getAllLocal() => _box.values.map((e) =>
    Medication.fromJson(Map<String, dynamic>.from(e as Map))).toList()
    ..sort((a, b) => a.name.compareTo(b.name));

  Medication? getById(String id) {
    final data = _box.get(id);
    if (data == null) return null;
    return Medication.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<void> addLocal(Medication med) async =>
    await _box.put(med.id, med.toJson());

  Future<void> updateLocal(Medication med) async =>
    await _box.put(med.id, med.toJson());

  Future<void> removeLocal(String id) async =>
    await _box.delete(id);

  Future<Medication> recordTake(String id, bool wasTaken) async {
    final med = getById(id);
    if (med == null) throw Exception('Medication not found');
    final updated = med.recordEvent(wasTaken);
    await updateLocal(updated);
    return updated;
  }

  /// Upload local data to Firestore
  Future<void> syncToFirestore(String uid) async {
    final batch = _firestore.batch();
    final col = _firestore.collection('users').doc(uid).collection('medications');
    for (final key in _box.keys) {
      batch.set(
        col.doc(key.toString()),
        Map<String, dynamic>.from(_box.get(key) as Map),
        SetOptions(merge: true),
      );
    }
    await batch.commit();
  }

  /// Download from Firestore — MERGE with local, don't overwrite
  /// Only adds records that don't exist locally
  /// For existing records, keeps the one with more history entries
  Future<void> fetchFromFirestore(String uid) async {
    final snap = await _firestore
        .collection('users').doc(uid).collection('medications').get();

    for (final doc in snap.docs) {
      final remoteData = doc.data();
      final localData = _box.get(doc.id);

      if (localData == null) {
        // Remote exists, local doesn't — add it
        await _box.put(doc.id, remoteData);
      } else {
        // Both exist — keep the one with more history
        final localMap = Map<String, dynamic>.from(localData as Map);
        final localHistory = (localMap['history'] as List?)?.length ?? 0;
        final remoteHistory = (remoteData['history'] as List?)?.length ?? 0;

        if (remoteHistory > localHistory) {
          await _box.put(doc.id, remoteData);
        }
        // Otherwise keep local (it has more/equal data)
      }
    }
  }

  Medication createMed({
    required String name, required String dosage, required String schedule,
    String? notes, int? totalPills, int pillsPerDose = 1,
  }) => Medication(
    id: _uuid.v4(), name: name, dosage: dosage, schedule: schedule,
    notes: notes, totalPills: totalPills, pillsRemaining: totalPills,
    pillsPerDose: pillsPerDose, createdAt: DateTime.now(),
  );
}
