import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user.dart';

class UserService {
  final _db = FirebaseFirestore.instance;

  // ── Create user doc on signup (default role: patient) ─────────────────────
  Future<void> createUser({
    required String uid,
    required String email,
    String? phone,
    String role = 'patient',
  }) async {
    await _db.collection('users').doc(uid).set({
      'email': email,
      'role': role,
      'phone': phone ?? '',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // ── Fetch user role from Firestore ────────────────────────────────────────
  Future<AppUser?> getUser(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists || doc.data() == null) return null;
    return AppUser.fromMap(uid, doc.data()!);
  }

  // ── Admin: create ambulance account ──────────────────────────────────────
  Future<void> setRole(String uid, String role) async {
    await _db.collection('users').doc(uid).update({'role': role});
  }
}
