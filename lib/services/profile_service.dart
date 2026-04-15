import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive/hive.dart';
import '../models/user_profile.dart';

class ProfileService {
  static const String boxName = 'profile_box';
  static const String _profileKey = 'user_profile';
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  Box get _box => Hive.box(boxName);

  UserProfile? getLocal() {
    final data = _box.get(_profileKey);
    if (data == null) return null;
    return UserProfile.fromJson(Map<String, dynamic>.from(data as Map));
  }

  Future<void> saveLocal(UserProfile profile) async =>
    await _box.put(_profileKey, profile.toJson());

  Future<void> saveToFirestore(UserProfile profile) async =>
    await _firestore.collection('users').doc(profile.uid)
      .set(profile.toJson(), SetOptions(merge: true));

  Future<UserProfile?> fetchFromFirestore(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists || doc.data() == null) return null;
    final profile = UserProfile.fromJson(doc.data()!);
    await saveLocal(profile);
    return profile;
  }

  Future<void> save(UserProfile profile) async {
    await saveLocal(profile);
    try { await saveToFirestore(profile); } catch (_) {}
  }

  Future<void> clearLocal() async => await _box.delete(_profileKey);
}
