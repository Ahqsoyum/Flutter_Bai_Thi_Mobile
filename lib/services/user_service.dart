import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user.dart';

class UserService {
  final _collection = FirebaseFirestore.instance.collection('users');

  /// Login bằng email hoặc phone
  Future<User?> login(String account, String password) async {
    // tìm theo email
    var emailQuery = await _collection
        .where('email', isEqualTo: account)
        .where('password', isEqualTo: password)
        .limit(1)
        .get();

    if (emailQuery.docs.isNotEmpty) {
      final doc = emailQuery.docs.first;
      return User.fromFirestore(doc.id, doc.data());
    }

    // nếu không có email → tìm theo phone
    var phoneQuery = await _collection
        .where('phone', isEqualTo: account)
        .where('password', isEqualTo: password)
        .limit(1)
        .get();

    if (phoneQuery.docs.isNotEmpty) {
      final doc = phoneQuery.docs.first;
      return User.fromFirestore(doc.id, doc.data());
    }

    return null;
  }
}
