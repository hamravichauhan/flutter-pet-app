import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PetsService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String get uid => _auth.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> get _pets => _db
      .collection('pets')
      .withConverter<Map<String, dynamic>>(
        fromFirestore: (snap, _) => snap.data() ?? {},
        toFirestore: (data, _) => data,
      );

  Stream<QuerySnapshot<Map<String, dynamic>>> feedStream() {
    return _pets.orderBy('createdAt', descending: true).snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> myPetsStream() {
    return _pets
        .where('ownerId', isEqualTo: uid)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  Future<void> addPet({
    required String name,
    required String category,
    required String breed,
    required String gender,
    required int ageMonths,
    required String city,
    required String description,
    required String ownerPhoneNumber,
    required String imageUrl, // ✅ NEW
  }) async {
    final user = _auth.currentUser!;
    await _db.collection('pets').add({
      'name': name.trim(),
      'category': category.trim(),
      'breed': breed.trim(),
      'gender': gender.trim(),
      'ageMonths': ageMonths,
      'city': city.trim(),
      'description': description.trim(),
      'imageUrl': imageUrl.trim(), // ✅ SAVE CLOUDINARY URL
      'ownerId': user.uid,
      'ownerName': user.email ?? 'User',
      'ownerPhoneNumber': ownerPhoneNumber.trim(),
      'isAdopted': false,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updatePet(String petId, Map<String, dynamic> updates) async {
    await _db.collection('pets').doc(petId).update(updates);
  }

  Future<void> deletePet(String petId) async {
    await _db.collection('pets').doc(petId).delete();
  }
}
