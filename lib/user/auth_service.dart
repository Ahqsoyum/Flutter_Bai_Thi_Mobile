import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Đăng nhập: Trả về Map chứa ID và dữ liệu User
  Future<Map<String, dynamic>?> login(String account, String password) async {
    try {
      final acc = account.trim();
      final pass = password.trim();
      if (acc.isEmpty || pass.isEmpty) return null;

      QuerySnapshot<Map<String, dynamic>> snapshot;
      // Tìm theo mail hoặc phone dựa trên input
      if (acc.contains('@')) {
        snapshot = await _firestore.collection('users').where('mail', isEqualTo: acc).limit(1).get();
      } else {
        snapshot = await _firestore.collection('users').where('phone', isEqualTo: acc).limit(1).get();
      }

      if (snapshot.docs.isEmpty) return null;

      final doc = snapshot.docs.first;
      final data = doc.data();

      if (data['password'] != pass) return null;

      return {'id': doc.id, ...data};
    } catch (e) {
      print("Error Login Service: $e");
      return null;
    }
  }

  /// Đăng ký: Trả về String thông báo lỗi hoặc null nếu thành công
  Future<String?> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    try {
      // Kiểm tra trùng lặp trước khi đăng ký
      final emailCheck = await _firestore.collection('users').where('mail', isEqualTo: email).get();
      if (emailCheck.docs.isNotEmpty) return "Email này đã tồn tại!";

      final phoneCheck = await _firestore.collection('users').where('phone', isEqualTo: phone).get();
      if (phoneCheck.docs.isNotEmpty) return "Số điện thoại này đã tồn tại!";

      // Thêm mới vào Firestore
      await _firestore.collection('users').add({
        'name': name,
        'mail': email,
        'phone': phone,
        'password': password,
      });

      return null;
    } catch (e) {
      return "Lỗi hệ thống: $e";
    }
  }
}