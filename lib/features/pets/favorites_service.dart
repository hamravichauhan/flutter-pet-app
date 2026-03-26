import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FavoritesService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String get uid => _auth.currentUser!.uid;

  DocumentReference<Map<String, dynamic>> _favDoc(String petId) =>
      _db.collection('users').doc(uid).collection('favorites').doc(petId);

  Stream<bool> isFavoriteStream(String petId) {
    return _favDoc(petId).snapshots().map((d) => d.exists);
  }

  Future<bool> isFavorite(String petId) async {
    final snap = await _favDoc(petId).get();
    return snap.exists;
  }

  Future<void> toggleFavorite(String petId) async {
    final ref = _favDoc(petId);
    final snap = await ref.get();

    if (snap.exists) {
      await ref.delete();
    } else {
      await ref.set({
        'petRef': _db.collection('pets').doc(petId),
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> favoritesStream() {
    return _db
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }
}
