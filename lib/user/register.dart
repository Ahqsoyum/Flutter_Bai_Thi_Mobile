import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  String errorUser = "", errorEmail = "", errorPhone = "", errorPass = "", errorConfirm = "";
  bool showPass = false;
  bool isLoading = false;

  void handleRegister() async {
    setState(() {
      errorUser = _nameCtrl.text.isEmpty ? "Nhập tên" : "";
      errorEmail = !_emailCtrl.text.contains('@') ? "Email không hợp lệ" : "";
      errorPhone = _phoneCtrl.text.length != 10 ? "SĐT phải 10 số" : "";
      errorPass = _passCtrl.text.length < 6 ? "Mật khẩu ≥ 6 ký tự" : "";
      errorConfirm = _confirmCtrl.text != _passCtrl.text ? "Mật khẩu không khớp" : "";
    });

    if ([errorUser, errorEmail, errorPhone, errorPass, errorConfirm].any((e) => e.isNotEmpty)) return;

    setState(() => isLoading = true);
    final error = await context.read<AuthProvider>().registerUser(
      name: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      password: _passCtrl.text.trim(),
    );

    if (!mounted) return;
    setState(() => isLoading = false);

    if (error == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Đăng ký thành công!"), backgroundColor: Colors.green));
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity, height: double.infinity,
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
                const Text('Create Account', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Colors.white)),
                const SizedBox(height: 30),
                _buildField(controller: _nameCtrl, hint: "Username", icon: Icons.person, error: errorUser),
                const SizedBox(height: 15),
                _buildField(controller: _emailCtrl, hint: "Email", icon: Icons.email, error: errorEmail, type: TextInputType.emailAddress),
                const SizedBox(height: 15),
                _buildField(controller: _phoneCtrl, hint: "Phone Number", icon: Icons.phone, error: errorPhone, type: TextInputType.phone),
                const SizedBox(height: 15),
                _buildField(controller: _passCtrl, hint: "Password", icon: Icons.lock, error: errorPass, isPass: true),
                const SizedBox(height: 15),
                _buildField(controller: _confirmCtrl, hint: "Confirm Password", icon: Icons.check_circle, error: errorConfirm, isPass: true),
                const SizedBox(height: 40),
                SizedBox(
                  width: double.infinity, height: 55,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : handleRegister,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.blue, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                    child: isLoading ? const CircularProgressIndicator() : const Text("Đăng ký", style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
                TextButton(onPressed: () => Navigator.pop(context), child: const Text("Đã có tài khoản", style: TextStyle(color: Colors.white))),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField({required TextEditingController controller, required String hint, required IconData icon, required String error, bool isPass = false, TextInputType type = TextInputType.text}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), borderRadius: BorderRadius.circular(15)),
          child: TextField(
            controller: controller, obscureText: isPass ? !showPass : false, keyboardType: type,
            style: const TextStyle(color: Colors.black87), // Chữ đen trên nền trắng
            decoration: InputDecoration(
              hintText: hint, prefixIcon: Icon(icon, color: Colors.blue),
              suffixIcon: isPass ? IconButton(icon: Icon(showPass ? Icons.visibility : Icons.visibility_off), onPressed: () => setState(() => showPass = !showPass)) : null,
              border: InputBorder.none, contentPadding: const EdgeInsets.all(18),
            ),
          ),
        ),
        if (error.isNotEmpty) Padding(padding: const EdgeInsets.only(left: 10, top: 5), child: Text(error, style: const TextStyle(color: Colors.red, fontWeight: FontWeight.w700, fontSize: 14))),
      ],
    );
  }
}