// lib/services/wishlist.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../product_model.dart';

class WishlistService {
  final _db = FirebaseFirestore.instance;
  final user = FirebaseAuth.instance.currentUser;

  Stream<QuerySnapshot<Map<String, dynamic>>> stream() {
    return _db
        .collection("users")
        .doc(user!.uid)
        .collection("wishlist")
        .snapshots();
  }

  Future<void> add(Map<String, dynamic> data) async {
    return _db
        .collection("users")
        .doc(user!.uid)
        .collection("wishlist")
        .doc()        // auto-id
        .set(data);
  }

  Future<void> remove(String id) async {
    return _db
        .collection("users")
        .doc(user!.uid)
        .collection("wishlist")
        .doc(id)
        .delete();
  }
}
