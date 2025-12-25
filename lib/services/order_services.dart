import 'package:cloud_firestore/cloud_firestore.dart';
import 'firestore_services.dart';
import 'package:uuid/uuid.dart';

class OrdersService {
  final FirestoreService fs;
  final _uuid = const Uuid();
  OrdersService(this.fs);

  CollectionReference orders(String uid) => fs.userDoc(uid).collection('orders');

  Stream<QuerySnapshot> ordersStream(String uid) =>
      orders(uid).orderBy('createdAt', descending: true).snapshots();

  Future<void> createOrder(String uid, Map<String, dynamic> order) async {
    final id = _uuid.v4();
    await orders(uid).doc(id).set({
      ...order,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<DocumentSnapshot> getOrder(String uid, String id) async {
    return await orders(uid).doc(id).get();
  }
}
