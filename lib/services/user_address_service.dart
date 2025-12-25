import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserAddressService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  CollectionReference _addressRef(String uid) =>
      _db.collection('users').doc(uid).collection('addresses');

  Future<List<Map<String, dynamic>>> getAddresses() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return [];

    final snap = await FirebaseFirestore.instance
        .collection("users")
        .doc(user.uid)
        .collection("addresses")
        .get();

    return snap.docs.map((e) {
      final data = e.data() as Map<String, dynamic>;
      data["id"] = e.id;
      return data;
    }).toList();
  }


  Future<void> addAddress(Map<String, dynamic> data) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _addressRef(user.uid).add(data);
  }
}
