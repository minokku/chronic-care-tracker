import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../models/symptom_entry.dart';

class SymptomService {
  static const String boxName = 'symptoms_box';
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = const Uuid();
  Box get _box => Hive.box(boxName);

  List<SymptomEntry> getAllLocal() => _box.values.map((e) =>
    SymptomEntry.fromJson(Map<String, dynamic>.from(e as Map))).toList()
    ..sort((a, b) => b.date.compareTo(a.date));

  Future<void> addLocal(SymptomEntry entry) async =>
    await _box.put(entry.id, entry.toJson());

  Future<void> removeLocal(String id) async => await _box.delete(id);

  Future<void> syncToFirestore(String uid) async {
    final batch = _firestore.batch();
    final col = _firestore.collection('users').doc(uid).collection('symptoms');
    for (final key in _box.keys) {
      batch.set(col.doc(key.toString()),
        Map<String, dynamic>.from(_box.get(key) as Map), SetOptions(merge: true));
    }
    await batch.commit();
  }

  Future<void> fetchFromFirestore(String uid) async {
    final snap = await _firestore.collection('users').doc(uid).collection('symptoms').get();
    for (final doc in snap.docs) { await _box.put(doc.id, doc.data()); }
  }

  SymptomEntry createEntry({required int mood, required List<String> symptoms,
    String? notes, int? painLevel}) => SymptomEntry(
    id: _uuid.v4(), date: DateTime.now(), mood: mood,
    symptoms: symptoms, notes: notes, painLevel: painLevel);
}
