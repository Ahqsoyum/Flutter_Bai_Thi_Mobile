import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../models/order.dart';
import '../utils/currency_formatter.dart';
import 'order_detail_page.dart';

class OrderHistoryPage extends StatelessWidget {
  const OrderHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final userId = context.read<AuthProvider>().user?.id;
    final orderRef = FirebaseDatabase.instance.ref('orders').orderByChild('userId').equalTo(userId);

    return Scaffold(
      appBar: AppBar(title: const Text("Lịch sử đơn hàng"), backgroundColor: const Color(0xFF4FACFE), foregroundColor: Colors.white),
      body: StreamBuilder(
        stream: orderRef.onValue,
        builder: (context, snapshot) {
          if (!snapshot.hasData || snapshot.data!.snapshot.value == null) return const Center(child: Text("Giỏ hàng trống"));
          
          Map<dynamic, dynamic> data = snapshot.data!.snapshot.value as Map;
          List<OrderModel> orders = data.entries.map((e) => OrderModel.fromMap(e.key, e.value)).toList();
          orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));

          return ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              
              // KIỂM TRA TỰ ĐỘNG HỦY ĐƠN SAU 1 GIỜ
              _autoCancelOldOrder(order);

              final bool canCancel = _checkCanCancel(order);

              return Card(
                child: ListTile(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => OrderDetailPage(order: order))),
                  title: Text("Đơn #${order.id.substring(0,6)} - ${order.status}"),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Ngày: ${order.createdAt}"),
                      Text("Tổng: ${CurrencyFormatter.format(order.totalAmount)}"),
                      if (order.paymentMethod == 'Transfer')
                        Text(order.isPaidConfirmed ? "✅ Đã xác nhận chuyển" : "⚠️ Chưa xác nhận chuyển", 
                             style: TextStyle(color: order.isPaidConfirmed ? Colors.green : Colors.orange, fontSize: 12)),
                    ],
                  ),
                  trailing: canCancel 
                    ? IconButton(icon: const Icon(Icons.cancel, color: Colors.red), onPressed: () => _confirmCancel(context, order.id))
                    : const Icon(Icons.chevron_right),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // Hàm tự động cập nhật trạng thái đơn quá hạn lên Firebase
  void _autoCancelOldOrder(OrderModel order) {
    if (order.status == 'Pending' && !order.isPaidConfirmed) {
      final diff = DateTime.now().difference(order.createdAt).inHours;
      if (diff >= 1) {
        FirebaseDatabase.instance.ref('orders/${order.id}').update({'status': 'Cancelled'});
      }
    }
  }

  bool _checkCanCancel(OrderModel order) {
    if (order.status != 'Pending') return false;
    // Nếu là tiền mặt: Quá 2 tiếng không được hủy
    if (order.paymentMethod == 'Cash') {
      return DateTime.now().difference(order.createdAt).inHours < 2;
    }
    // Nếu là chuyển khoản: Chỉ được hủy khi CHƯA xác nhận đã chuyển
    if (order.paymentMethod == 'Transfer') {
      return !order.isPaidConfirmed;
    }
    return false;
  }

  void _confirmCancel(BuildContext context, String orderId) {
    showDialog(context: context, builder: (ctx) => AlertDialog(
      title: const Text("Hủy đơn"),
      content: const Text("Bạn có chắc muốn hủy đơn hàng này?"),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Không")),
        TextButton(onPressed: () {
          FirebaseDatabase.instance.ref('orders/$orderId').update({'status': 'Cancelled'});
          Navigator.pop(ctx);
        }, child: const Text("Hủy đơn", style: TextStyle(color: Colors.red))),
      ],
    ));
  }
}