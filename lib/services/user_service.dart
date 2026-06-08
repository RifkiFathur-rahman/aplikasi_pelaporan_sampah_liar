import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserService {
  static Future<bool> isAdmin() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) return false;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();

    if (!doc.exists) return false;

    return doc.data()?['role'] == 'admin';
  }
}