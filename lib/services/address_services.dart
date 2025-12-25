import 'package:cloud_firestore/cloud_firestore.dart';
import 'firestore_services.dart';
import 'package:uuid/uuid.dart';

class AddressService {
  final FirestoreService fs;
  final _uuid = const Uuid();
  AddressService(this.fs);

  CollectionReference addresses(String uid) => fs.userDoc(uid).collection('addresses');

  Stream<QuerySnapshot> streamAddresses(String uid) =>
      addresses(uid).orderBy('createdAt', descending: true).snapshots();

  Future<void> addAddress(String uid, Map<String, dynamic> data) async {
    final id = _uuid.v4();
    await addresses(uid).doc(id).set({
      ...data,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateAddress(String uid, String id, Map<String, dynamic> data) async {
    await addresses(uid).doc(id).update(data);
  }

  Future<void> deleteAddress(String uid, String id) async {
    await addresses(uid).doc(id).delete();
  }
}
