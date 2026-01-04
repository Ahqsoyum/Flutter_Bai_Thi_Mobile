import 'package:bai_thi/pages/order_history_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bai_thi/providers/auth_provider.dart';
import 'package:bai_thi/models/user.dart'; 
import 'package:bai_thi/pages/edit_profile_page.dart';
import 'package:bai_thi/pages/address_manager_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.user; // Lúc này user đã là Object User

    return Scaffold(
      backgroundColor: const Color(0xFFF6F9FC),
      body: Column(
        children: [
          _buildHeader(user),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  _buildSectionTitle("Tài khoản của tôi"),
                  _buildMenuCard([
                    _buildMenuItem(Icons.person_outline, "Sửa thông tin cá nhân", () {
                      // Chuyển đến trang Edit
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const EditProfilePage()),
                      );
                    }),
                    _buildMenuItem(Icons.location_on_outlined, "Địa chỉ nhận hàng", () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const AddressManagerPage()),
                      );
                    }),
                    _buildMenuItem(Icons.history_outlined, "Lịch sử đơn hàng", () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const OrderHistoryPage()),
                      );
                    }),
                  ]),
                  const SizedBox(height: 20),
                  _buildSectionTitle("Hỗ trợ & Chính sách"),
                  _buildSupportTable(),
                ],
              ),
            ),
          ),
          _buildLogoutButton(context),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  void _handleLogout(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text("Xác nhận"),
        content: const Text("Bạn có muốn đăng xuất không?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Hủy")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () {
              Navigator.pop(ctx); // Đóng dialog
              
              // 1. Gọi logout trong provider
              Provider.of<AuthProvider>(context, listen: false).logout();

              // 2. Ép buộc điều hướng về trang đầu tiên (Login) và xóa sạch lịch sử
              // Việc này đảm bảo IndexedStack của MainWrapper bị hủy hoàn toàn
              Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
            },
            child: const Text("Đăng xuất", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(User? user) { // Truyền vào Object User
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: 60, bottom: 30),
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [Color(0xFF4FACFE), Color(0xFF00F2FE)]),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
      ),
      child: Column(
        children: [
          const CircleAvatar(radius: 45, backgroundColor: Colors.white, child: Icon(Icons.person, size: 60, color: Colors.grey)),
          const SizedBox(height: 12),
          // Sửa lại thành user.name và user.email (đã qua lọc từ factory)
          Text(user?.name ?? "Người dùng", style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
          Text(user?.email ?? "Email chưa cập nhật", style: const TextStyle(color: Colors.white70, fontSize: 14)),
        ],
      ),
    );
  }

  // ... (Giữ nguyên các widget UI bên dưới: _buildMenuCard, _buildMenuItem, v.v.)
  Widget _buildMenuCard(List<Widget> items) => Container(decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)]), child: Column(children: items));
  Widget _buildMenuItem(IconData icon, String title, VoidCallback onTap) => ListTile(leading: Icon(icon, color: const Color(0xFF4FACFE)), title: Text(title), trailing: const Icon(Icons.chevron_right, size: 20), onTap: onTap);
  Widget _buildSupportTable() => Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)), child: Column(children: [Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("Tư vấn kỹ thuật", style: TextStyle(color: Colors.grey)), const Text("0949.405.449", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4FACFE)))]), const Divider(), Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("Khiếu nại", style: TextStyle(color: Colors.grey)), const Text("0358.592.371", style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4FACFE)))])]));
  Widget _buildSectionTitle(String title) => Padding(padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4), child: Align(alignment: Alignment.centerLeft, child: Text(title, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold))));
  Widget _buildLogoutButton(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: ElevatedButton(onPressed: () => _handleLogout(context), style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent.withOpacity(0.1), foregroundColor: Colors.redAccent, minimumSize: const Size(double.infinity, 50), elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), child: const Text("Đăng xuất", style: TextStyle(fontWeight: FontWeight.bold))));
}