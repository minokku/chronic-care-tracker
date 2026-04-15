import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/medication.dart';

class CaregiverService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String generateCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rand = Random.secure();
    return List.generate(6, (_) => chars[rand.nextInt(chars.length)]).join();
  }

  Future<void> publishPatientData({
    required String code,
    required String patientUid,
    required String patientName,
    required List<Medication> meds,
  }) async {
    final medData = meds.map((m) => {
      'name': m.name, 'dosage': m.dosage, 'schedule': m.schedule,
      'taken': m.taken, 'streak': m.currentStreak,
      'pillsRemaining': m.pillsRemaining, 'needsRefill': m.needsRefill,
    }).toList();

    await _firestore.collection('caregiver_links').doc(code).set({
      'patientUid': patientUid,
      'patientName': patientName,
      'medications': medData,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<Map<String, dynamic>?> fetchPatientData(String code) async {
    final doc = await _firestore.collection('caregiver_links').doc(code.toUpperCase()).get();
    return doc.exists ? doc.data() : null;
  }
}
