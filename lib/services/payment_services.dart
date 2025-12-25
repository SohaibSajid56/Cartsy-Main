// lib/services/payment_services.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firestore_services.dart';
import 'package:uuid/uuid.dart';

/// Stores ONLY card metadata in Firestore (safe for demo apps)
/// Not real payment processing.
class PaymentService {
  final FirestoreService fs;
  final _uuid = const Uuid();

  PaymentService(this.fs);

  CollectionReference<Map<String, dynamic>> _paymentCol(String uid) =>
      fs.userDoc(uid).collection('paymentMethods');

  /// Stream user payment methods
  Stream<QuerySnapshot<Map<String, dynamic>>> paymentsStream(String uid) {
    return _paymentCol(uid)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  /// Add a payment method (metadata only)
  Future<void> addMethod(String uid, Map<String, dynamic> method) async {
    final id = _uuid.v4();

    await _paymentCol(uid).doc(id).set({
      'brand': method['brand'],
      'last4': method['last4'],
      'token': method['token'], // Fake token or placeholder
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Remove a saved card
  Future<void> removeMethod(String uid, String id) {
    return _paymentCol(uid).doc(id).delete();
  }
}
