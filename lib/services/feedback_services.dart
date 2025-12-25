import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FeedbackService {
  final _db = FirebaseFirestore.instance;

  Stream<QuerySnapshot<Map<String, dynamic>>> streamReviews(String productId) {
    return _db
        .collection("products")
        .doc(productId)
        .collection("reviews")
        .orderBy("timestamp", descending: true)
        .snapshots();
  }

  Future<void> addReview(String productId, String comment, int rating) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await _db
        .collection("products")
        .doc(productId)
        .collection("reviews")
        .add({
      "userId": user.uid,
      "userName": user.email ?? "User",
      "comment": comment,
      "rating": rating,
      "timestamp": FieldValue.serverTimestamp(),
    });
  }
}
