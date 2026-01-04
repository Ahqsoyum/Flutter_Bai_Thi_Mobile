import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/order.dart';
import '../utils/currency_formatter.dart';
import 'transfer_payment_page.dart';

class OrderDetailPage extends StatelessWidget {
  final OrderModel order;

  const OrderDetailPage({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final Color primaryBlue = const Color(0xFF4FACFE);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text("Đơn hàng #${order.id.substring(0, 6)}"),
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // 1. HEADER TRẠNG THÁI
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: primaryBlue,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Column(
                children: [
                  _buildStatusIcon(order.status),
                  const SizedBox(height: 10),
                  Text(
                    _getStatusText(order.status),
                    style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    "Đặt lúc: ${order.createdAt.toString().split('.')[0]}",
                    style: TextStyle(color: Colors.white.withOpacity(0.8)),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 2. ĐỊA CHỈ
                  _buildSectionTitle("Địa chỉ nhận hàng"),
                  _buildInfoCard(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(order.address['name'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 4),
                        Text(order.address['phone'] ?? ''),
                        Text("${order.address['detail'] ?? ''}, ${order.address['ward'] ?? ''}, ${order.address['district'] ?? ''}, ${order.address['city'] ?? ''}"),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 3. DANH SÁCH SẢN PHẨM (Sửa lỗi không hiện tên)
                  _buildSectionTitle("Sản phẩm đã đặt"),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: order.items.length,
                    itemBuilder: (context, index) {
                      final item = order.items[index];
                      
                      // LOGIC MỚI: Nếu item['name'] null, ta hiển thị ID hoặc dùng FutureBuilder để lấy từ node products
                      String productName = item['name'] ?? "Sản phẩm #${item['id'] ?? item['product_id']}";
                      int price = item['price'] ?? 0;
                      int qty = item['quantity'] ?? 1;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(color: Colors.grey[50], borderRadius: BorderRadius.circular(8)),
                              child: Icon(Icons.shopping_bag_outlined, color: primaryBlue),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(productName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                                  const SizedBox(height: 4),
                                  Text("${CurrencyFormatter.format(price)} x $qty", style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                                ],
                              ),
                            ),
                            Text(CurrencyFormatter.format(price * qty), style: const TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 10),

                  // 4. THANH TOÁN & XÁC NHẬN
                  _buildInfoCard(
                    Column(
                      children: [
                        _buildPriceRow("Phương thức:", order.paymentMethod == 'Cash' ? "Tiền mặt" : "Chuyển khoản"),
                        
                        // SỬA LOGIC TRẠNG THÁI XÁC NHẬN TẠI ĐÂY
                        if (order.paymentMethod == 'Transfer')
                          _buildPriceRow(
                            "Xác nhận:", 
                            order.status == 'Cancelled' 
                                ? "Đơn đã hủy" // Nếu đơn hủy thì hiện "Đơn đã hủy"
                                : (order.isPaidConfirmed ? "Đã xác nhận chuyển" : "Chờ xác nhận"), 
                            color: order.status == 'Cancelled' 
                                ? Colors.red 
                                : (order.isPaidConfirmed ? Colors.green : Colors.orange)
                          ),
                          
                        const Divider(height: 30),
                        _buildPriceRow(
                          "TỔNG CỘNG", 
                          CurrencyFormatter.format(order.totalAmount), 
                          isBold: true, 
                          color: Colors.redAccent
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  // NÚT XÁC NHẬN (Chỉ hiện khi đơn chưa hủy và chưa xác nhận)
                  if (order.paymentMethod == 'Transfer' && !order.isPaidConfirmed && order.status == 'Pending')
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        icon: const Icon(Icons.qr_code),
                        label: const Text("XÁC NHẬN THANH TOÁN", style: TextStyle(fontWeight: FontWeight.bold)),
                        onPressed: () => Navigator.push(
                          context, 
                          MaterialPageRoute(builder: (context) => TransferPaymentPage(orderId: order.id, totalAmount: order.totalAmount))
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- UI COMPONENTS ---
  Widget _buildSectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(left: 4, bottom: 8),
    child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
  );

  Widget _buildInfoCard(Widget content) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white, 
      borderRadius: BorderRadius.circular(15),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
    ),
    child: content,
  );

  Widget _buildPriceRow(String label, String value, {bool isBold = false, Color? color}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: isBold ? 16 : 14, fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
        Text(value, style: TextStyle(fontSize: isBold ? 18 : 14, fontWeight: FontWeight.bold, color: color ?? Colors.black87)),
      ],
    ),
  );

  Widget _buildStatusIcon(String status) {
    if (status == 'Cancelled') return const Icon(Icons.cancel_outlined, color: Colors.white, size: 60);
    if (status == 'Delivered') return const Icon(Icons.check_circle_outline, color: Colors.white, size: 60);
    return const Icon(Icons.access_time, color: Colors.white, size: 60);
  }

  String _getStatusText(String status) {
    if (status == 'Cancelled') return "Đã hủy đơn";
    if (status == 'Delivered') return "Đã hoàn thành";
    return "Đang xử lý";
  }
}