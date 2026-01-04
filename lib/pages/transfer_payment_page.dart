import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import '../utils/currency_formatter.dart';

class TransferPaymentPage extends StatelessWidget {
  final String orderId;
  final int totalAmount;

  const TransferPaymentPage({
    super.key, 
    required this.orderId, 
    required this.totalAmount
  });

  @override
  Widget build(BuildContext context) {
    final Color primaryBlue = const Color(0xFF4FACFE);
    
    // Thông tin Vietinbank của bạn
    final String bankId = "Vietinbank"; 
    final String accountNo = "106877010357"; 
    final String accountName = "CAO XUAN KY ANH";

    // Link tạo QR tự động
    final String qrUrl = "https://img.vietqr.io/image/$bankId-$accountNo-compact.png?amount=$totalAmount&addInfo=DH${orderId.substring(0,6)}";

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Thanh toán chuyển khoản"),
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
        // Cho phép quay lại để người dùng có thể thanh toán sau
        automaticallyImplyLeading: true, 
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(Icons.qr_code_scanner, size: 60, color: Color(0xFF4FACFE)),
            const SizedBox(height: 10),
            const Text(
              "Quét mã QR để thanh toán",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            
            // HIỂN THỊ MÃ QR
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade200),
                borderRadius: BorderRadius.circular(15),
                color: Colors.white,
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)
                ],
              ),
              child: Image.network(
                qrUrl,
                width: 250,
                height: 250,
                errorBuilder: (context, error, stackTrace) => const Icon(Icons.qr_code_2, size: 200, color: Colors.grey),
              ),
            ),
            
            const SizedBox(height: 25),
            
            // THÔNG TIN CHI TIẾT
            _buildBankDetail("Ngân hàng", bankId),
            _buildBankDetail("Chủ tài khoản", accountName),
            _buildBankDetail("Số tài khoản", accountNo),
            _buildBankDetail("Số tiền", CurrencyFormatter.format(totalAmount)),
            _buildBankDetail("Nội dung", "DH${orderId.substring(0,6)}"),
            
            const SizedBox(height: 30),
            
            // CẢNH BÁO
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.amber.withOpacity(0.5)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.amber, size: 20),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      "Vui lòng không sửa nội dung chuyển khoản để hệ thống tự động xác nhận nhanh hơn.",
                      style: TextStyle(fontSize: 13, color: Colors.black87),
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 30),
            
            // NÚT XÁC NHẬN
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () async {
                  // Cập nhật trường isPaidConfirmed lên Firebase
                  await FirebaseDatabase.instance
                      .ref('orders/$orderId')
                      .update({'isPaidConfirmed': true});

                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Đã gửi thông báo xác nhận chuyển khoản!")),
                    );
                    // Quay về trang chủ
                    Navigator.popUntil(context, (route) => route.isFirst);
                  }
                },
                child: const Text(
                  "XÁC NHẬN ĐÃ CHUYỂN", 
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
                ),
              ),
            ),
            
            // NÚT THANH TOÁN SAU
            TextButton(
              onPressed: () {
                Navigator.popUntil(context, (route) => route.isFirst);
              },
              child: const Text(
                "Thanh toán sau", 
                style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w500)
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBankDetail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        ],
      ),
    );
  }
}