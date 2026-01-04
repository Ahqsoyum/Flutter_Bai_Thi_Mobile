import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _oldPassController;
  late TextEditingController _newPassController;
  late TextEditingController _confirmPassController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final user = Provider.of<AuthProvider>(context, listen: false).user;
    _nameController = TextEditingController(text: user?.name);
    _phoneController = TextEditingController(text: user?.phone);
    _emailController = TextEditingController(text: user?.email);
    _oldPassController = TextEditingController();
    _newPassController = TextEditingController();
    _confirmPassController = TextEditingController();
  }

  // Hàm validate Email
  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) return "Vui lòng nhập email";
    final emailRegExp = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegExp.hasMatch(value)) return "Định dạng email không hợp lệ (vd: abc@gmail.com)";
    return null;
  }

  void _onSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    final auth = Provider.of<AuthProvider>(context, listen: false);

    final error = await auth.updateUserProfile(
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      email: _emailController.text.trim(),
      oldPassword: _oldPassController.text.trim(),
      newPassword: _newPassController.text.trim(),
    );

    setState(() => _isLoading = false);

    if (error == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("✅ Cập nhật thành công!")));
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("❌ $error"), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Chỉnh sửa thông tin")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildInput("Họ tên", _nameController, Icons.person, (v) => v!.isEmpty ? "Cần nhập họ tên" : null),
              const SizedBox(height: 10),
              _buildInput("Số điện thoại", _phoneController, Icons.phone, (v) => v!.length < 10 ? "SĐT không hợp lệ" : null),
              const SizedBox(height: 10),
              _buildInput("Email", _emailController, Icons.email, _validateEmail),
              const Divider(height: 40),
              const Align(alignment: Alignment.centerLeft, child: Text("Đổi mật khẩu (bỏ trống nếu không đổi)", style: TextStyle(fontWeight: FontWeight.bold))),
              const SizedBox(height: 10),
              _buildInput("Mật khẩu cũ", _oldPassController, Icons.lock_outline, null, isPass: true),
              const SizedBox(height: 10),
              _buildInput("Mật khẩu mới", _newPassController, Icons.lock_reset, (v) {
                if (_oldPassController.text.isNotEmpty && v!.length < 6) return "Mật khẩu mới ít nhất 6 ký tự";
                return null;
              }, isPass: true),
              const SizedBox(height: 10),
              _buildInput("Xác nhận mật khẩu mới", _confirmPassController, Icons.check_circle_outline, (v) {
                if (v != _newPassController.text) return "Mật khẩu xác nhận không khớp";
                return null;
              }, isPass: true),
              const SizedBox(height: 30),
              _isLoading 
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _onSave,
                    style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50), backgroundColor: const Color(0xFF4FACFE), foregroundColor: Colors.white),
                    child: const Text("XÁC NHẬN"),
                  ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInput(String label, TextEditingController ctrl, IconData icon, String? Function(String?)? validator, {bool isPass = false}) {
    return TextFormField(
      controller: ctrl,
      obscureText: isPass,
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon), border: const OutlineInputBorder()),
      validator: validator,
    );
  }
}