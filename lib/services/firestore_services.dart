import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  CollectionReference users() => _db.collection('users');
  DocumentReference userDoc(String uid) => users().doc(uid);
}
