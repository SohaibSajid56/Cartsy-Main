import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';

class StoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final _uuid = const Uuid();

  CollectionReference stores() => _db.collection('stores');

  Stream<QuerySnapshot> streamStores() =>
      stores().orderBy('createdAt', descending: true).snapshots();

  Future<void> addStore(Map<String, dynamic> data) async {
    final id = _uuid.v4();
    await stores().doc(id).set({
      ...data,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateStore(String id, Map<String, dynamic> data) async {
    await stores().doc(id).update(data);
  }

  Future<void> deleteStore(String id) async {
    await stores().doc(id).delete();
  }
}
