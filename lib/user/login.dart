import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../navbar/navbar.dart';
import '../constants/route_names.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // KHỞI TẠO CONTROLLER NGAY TẠI ĐÂY ĐỂ TRÁNH LỖI NULL
  final TextEditingController _accountController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  
  String errorUser = "";
  String errorPass = "";
  bool showPass = false;
  bool isLoading = false;

  @override
  void dispose() {
    // Giải phóng bộ nhớ
    _accountController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> handleLogin() async {
    final account = _accountController.text.trim();
    final password = _passwordController.text.trim();

    setState(() {
      errorUser = account.isEmpty ? "Vui lòng nhập email hoặc số điện thoại" : "";
      errorPass = password.isEmpty
          ? "Vui lòng nhập mật khẩu"
          : password.length < 6
              ? "Mật khẩu phải ≥ 6 ký tự"
              : "";
    });

    if (errorUser.isNotEmpty || errorPass.isNotEmpty) return;

    setState(() => isLoading = true);

    // Gọi hàm login từ AuthProvider
    final success = await context.read<AuthProvider>().login(account, password);

    if (!mounted) return;
    setState(() => isLoading = false);

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Đăng nhập thành công"), backgroundColor: Colors.green),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainWrapper()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Sai tài khoản hoặc mật khẩu"), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,    // Bắt đầu từ chính giữa phía trên
            end: Alignment.bottomCenter, // Kết thúc tại chính giữa phía dưới
            colors: [
              Color(0xFF4FACFE), // Màu xanh nhạt phía trên
              Color(0xFF00F2FE), // Màu xanh cyan ở giữa
              Color(0xFF06E09F), // Màu xanh lá nhẹ phía dưới
            ],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Column(
              children: [
                const Icon(Icons.lock_person, size: 100, color: Colors.white),
                const SizedBox(height: 20),
                const Text(
                  'Sign in',
                  style: TextStyle(fontSize: 40, fontWeight: FontWeight.w900, color: Colors.white),
                ),
                const SizedBox(height: 60),
                
                // Ô nhập tài khoản (Đã sửa màu để dễ nhìn)
                _buildInput(
                  controller: _accountController,
                  hint: "Email hoặc số điện thoại",
                  icon: Icons.person,
                  error: errorUser,
                ),
                const SizedBox(height: 20),
                
                // Ô nhập mật khẩu (Đã sửa màu để dễ nhìn)
                _buildInput(
                  controller: _passwordController,
                  hint: "Mật khẩu",
                  icon: Icons.lock,
                  isPass: true,
                  error: errorPass,
                ),
                
                const SizedBox(height: 40),
                _buildButton(
                  isLoading ? "Đang đăng nhập..." : "Đăng nhập",
                  isLoading ? null : handleLogin,
                ),
                TextButton(
                  onPressed: () => Navigator.pushNamed(context, RouteNames.register),
                  child: const Text(
                    "Chưa có tài khoản? Đăng ký ngay",
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInput({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required String error,
    bool isPass = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9), // Tăng độ đục để chữ đen nổi bật trên nền trắng
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))
            ]
          ),
          child: TextField(
            controller: controller, // Đã gán controller vào đây
            obscureText: isPass ? !showPass : false,
            style: const TextStyle(color: Colors.black87), // Chữ màu đen để tương phản tốt nhất
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: Colors.black38),
              prefixIcon: Icon(icon, color: Colors.blueAccent),
              suffixIcon: isPass
                  ? IconButton(
                      icon: Icon(showPass ? Icons.visibility : Icons.visibility_off, color: Colors.grey),
                      onPressed: () => setState(() => showPass = !showPass),
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
            ),
          ),
        ),
        if (error.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: 10, top: 5),
            child: Text(error, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w700, fontSize: 14)),
          ),
      ],
    );
  }

  Widget _buildButton(String text, VoidCallback? onPressed) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF4FACFE),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          elevation: 5,
        ),
        child: Text(text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ),
    );
  }
}