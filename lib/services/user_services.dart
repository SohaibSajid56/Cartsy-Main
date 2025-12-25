import 'package:cloud_firestore/cloud_firestore.dart';
import 'firestore_services.dart';


class UserService {
  final FirestoreService fs;
  UserService(this.fs);


  Future<void> setProfile(String uid, Map<String, dynamic> data) async {
    await fs.userDoc(uid).set({'profile': data}, SetOptions(merge: true));
  }


  Future<DocumentSnapshot<Map<String, dynamic>>> getProfile(String uid) async {
    return await fs.userDoc(uid).get();
  }
}