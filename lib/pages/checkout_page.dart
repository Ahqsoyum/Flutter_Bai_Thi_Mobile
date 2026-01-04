import 'package:bai_thi/pages/transfer_payment_page.dart';
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../models/address.dart';
import '../utils/currency_formatter.dart';
import 'address_manager_page.dart';

class CheckoutPage extends StatefulWidget {
  final List<Map<String, dynamic>> checkoutItems;
  final int totalAmount;

  const CheckoutPage({super.key, required this.checkoutItems, required this.totalAmount});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  String _paymentMethod = 'Cash';
  Address? _defaultAddress;

  @override
  void initState() {
    super.initState();
    _loadDefaultAddress();
  }

  void _loadDefaultAddress() async {
    final userId = context.read<AuthProvider>().user?.id;
    if (userId == null) return;

    final ref = FirebaseDatabase.instance.ref('addresses/$userId');
    final snapshot = await ref.orderByChild('isDefault').equalTo(true).get();

    if (snapshot.exists) {
      Map<dynamic, dynamic> data = snapshot.value as Map;
      setState(() {
        _defaultAddress = Address.fromMap(data.keys.first, data.values.first);
      });
    }
  }

  void _placeOrder() async {
    if (_defaultAddress == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Vui lòng thêm địa chỉ giao hàng!")),
      );
      return;
    }

    final userId = context.read<AuthProvider>().user?.id;
    final orderRef = FirebaseDatabase.instance.ref('orders');
    
    // Tạo key trước để lấy ID đơn hàng
    final String orderId = orderRef.push().key ?? '';
    
    // Đảm bảo mỗi item trong đơn hàng đều có trường 'name'
    // Nếu checkoutItems truyền từ Giỏ hàng đã có 'name' thì sẽ giữ nguyên
    final List<Map<String, dynamic>> orderItems = widget.checkoutItems.map((item) {
      return {
        'id': item['id'],
        'name': item['name'] ?? "Sản phẩm không tên", // Lưu tên sản phẩm vào đơn hàng
        'price': item['price'],
        'quantity': item['quantity'],
      };
    }).toList();

    final newOrder = {
      'userId': userId,
      'items': orderItems, // Sử dụng danh sách đã có tên sản phẩm
      'totalAmount': widget.totalAmount,
      'paymentMethod': _paymentMethod,
      'address': _defaultAddress!.toMap(),
      'createdAt': DateTime.now().toIso8601String(),
      'status': 'Pending',
      'isPaidConfirmed': false, // Trạng thái xác nhận cho chuyển khoản
    };

    try {
      // Lưu vào Firebase
      await orderRef.child(orderId).set(newOrder);
      
      // Xóa các sản phẩm đã mua khỏi giỏ hàng của user
      for (var item in widget.checkoutItems) {
        await FirebaseDatabase.instance.ref('carts/$userId/${item['id']}').remove();
      }

      if (!mounted) return;

      if (_paymentMethod == 'Transfer') {
        // Nếu là chuyển khoản, chuyển sang trang QR
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => TransferPaymentPage(
              orderId: orderId,
              totalAmount: widget.totalAmount,
            ),
          ),
        );
      } else {
        // Nếu là tiền mặt, hiện thông báo thành công
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            title: const Text("Thành công"),
            content: const Text("Đơn hàng của bạn đã được ghi nhận!"),
            actions: [
              TextButton(
                onPressed: () => Navigator.popUntil(context, (route) => route.isFirst), 
                child: const Text("Về trang chủ")
              )
            ],
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Có lỗi xảy ra: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryBlue = Color(0xFF4FACFE);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Xác nhận đơn hàng"), 
        backgroundColor: primaryBlue, 
        foregroundColor: Colors.white
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Địa chỉ nhận hàng", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 10),
            _defaultAddress == null
                ? OutlinedButton.icon(
                    onPressed: () => Navigator.push(
                      context, 
                      MaterialPageRoute(builder: (context) => const AddressManagerPage())
                    ).then((_) => _loadDefaultAddress()),
                    icon: const Icon(Icons.add),
                    label: const Text("Thêm địa chỉ giao hàng"),
                  )
                : Card(
                    child: ListTile(
                      title: Text("${_defaultAddress!.name} | ${_defaultAddress!.phone}", 
                        style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text("${_defaultAddress!.detail}, ${_defaultAddress!.ward}, ${_defaultAddress!.district}, ${_defaultAddress!.city}"),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                        context, 
                        MaterialPageRoute(builder: (context) => const AddressManagerPage())
                      ).then((_) => _loadDefaultAddress()),
                    ),
                  ),
            const Divider(height: 40),
            const Text("Sản phẩm", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            // Hiển thị danh sách sản phẩm trong giao diện xác nhận
            ...widget.checkoutItems.map((item) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.shopping_bag_outlined, color: primaryBlue),
                  title: Text(item['name'] ?? "Đang tải tên..."),
                  subtitle: Text("Số lượng: ${item['quantity']}"),
                  trailing: Text(CurrencyFormatter.format(item['price'] * item['quantity']),
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                )),
            const Divider(height: 40),
            const Text("Phương thức thanh toán", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            RadioListTile(
              title: const Text("Tiền mặt (COD)"),
              value: 'Cash',
              activeColor: primaryBlue,
              groupValue: _paymentMethod,
              onChanged: (val) => setState(() => _paymentMethod = val!),
            ),
            RadioListTile(
              title: const Text("Chuyển khoản"),
              value: 'Transfer',
              activeColor: primaryBlue,
              groupValue: _paymentMethod,
              onChanged: (val) => setState(() => _paymentMethod = val!),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white, 
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: const Offset(0, -2))]
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Tổng thanh toán", style: TextStyle(color: Colors.grey, fontSize: 12)),
                Text(
                  CurrencyFormatter.format(widget.totalAmount), 
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.redAccent)
                ),
              ],
            ),
            ElevatedButton(
              onPressed: _placeOrder,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryBlue, 
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
              ),
              child: const Text("Đặt hàng ngay", style: TextStyle(fontWeight: FontWeight.bold)),
            )
          ],
        ),
      ),
    );
  }
}