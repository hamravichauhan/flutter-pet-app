import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  User? get user => _auth.currentUser;
  String get uid => _auth.currentUser!.uid;

  Future<void> register({
    required String name,
    required String phoneNumber,
    required String email,
    required String password,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final uid = cred.user!.uid;

    await _db.collection('users').doc(uid).set({
      'name': name.trim(),
      'email': email.trim(),
      'phoneNumber': phoneNumber.trim(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> login({required String email, required String password}) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  // ✅ NEW: Profile stream
  Stream<DocumentSnapshot<Map<String, dynamic>>> profileStream() {
    final u = _auth.currentUser;
    if (u == null) {
      return const Stream.empty();
    }
    return _db.collection('users').doc(u.uid).snapshots();
  }

  // ✅ NEW: Update profile
  Future<void> updateProfile({
    required String name,
    required String phoneNumber,
  }) async {
    final u = _auth.currentUser;
    if (u == null) throw Exception("Not logged in");

    await _db.collection('users').doc(u.uid).set({
      'name': name.trim(),
      'phoneNumber': phoneNumber.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
