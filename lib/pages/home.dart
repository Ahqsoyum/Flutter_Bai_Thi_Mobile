import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:provider/provider.dart';

import 'package:bai_thi/models/product.dart';
import 'package:bai_thi/pages/product_detail.dart';
import 'package:bai_thi/utils/currency_formatter.dart';
import 'package:bai_thi/providers/auth_provider.dart';
import 'package:bai_thi/models/order.dart';
import 'package:bai_thi/pages/order_detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final DatabaseReference _productRef = FirebaseDatabase.instance.ref('products');
  final DatabaseReference _orderRef = FirebaseDatabase.instance.ref('orders');

  final List<String> superPetsIds = ['15', '48', '54', '4'];
  final List<String> newArrivalIds = ['38', '6', '22', '12', '65'];

  String _searchQuery = "";
  List<Product> _allProducts = []; 
  List<Product> _searchResults = [];
  
  // Lưu trữ danh sách OrderModel để hiển thị thông báo
  List<OrderModel> _realOrders = [];

  @override
  void initState() {
    super.initState();
    _loadAllProducts();
    _listenToOrderNotifications();
  }

  // LOGIC LẤY DỮ LIỆU THÔNG BÁO TỪ ĐƠN HÀNG 
  void _listenToOrderNotifications() {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final userId = auth.user?.id;
    if (userId == null) return;

    // Sử dụng đúng logic query như OrderHistoryPage của bạn
    _orderRef.orderByChild('userId').equalTo(userId).onValue.listen((event) {
      final data = event.snapshot.value;
      List<OrderModel> tempOrders = [];

      if (data != null && data is Map) {
        data.forEach((key, value) {
          tempOrders.add(OrderModel.fromMap(key.toString(), value));
        });

        // Sắp xếp đơn hàng mới nhất lên đầu để làm thông báo
        tempOrders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      }

      if (mounted) {
        setState(() {
          _realOrders = tempOrders;
        });
      }
    });
  }

  // Hàm phụ trợ để hiển thị text trạng thái thông báo
  String _getNotiContent(OrderModel order) {
    if (order.status == 'Cancelled') return "Đơn hàng đã bị hủy.";
    if (order.status == 'Delivered') return "Đơn hàng đã hoàn thành. Cảm ơn bạn!";
    if (order.paymentMethod == 'Transfer' && !order.isPaidConfirmed) {
      return "Đang chờ bạn xác nhận chuyển khoản.";
    }
    return "Đơn hàng đang được hệ thống xử lý.";
  }

  void _loadAllProducts() async {
    final snapshot = await _productRef.get();
    if (!mounted) return; 

    if (snapshot.exists) {
      final value = snapshot.value;
      List<Product> temp = [];
      if (value is Map) {
        value.forEach((key, val) {
          temp.add(Product.fromMap(key.toString(), Map<String, dynamic>.from(val)));
        });
      } else if (value is List) {
        for (int i = 0; i < value.length; i++) {
          if (value[i] != null) {
            temp.add(Product.fromMap(i.toString(), Map<String, dynamic>.from(value[i])));
          }
        }
      }
      if (mounted) {
        setState(() => _allProducts = temp);
      }
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query.trim();
      _searchResults = _searchQuery.isEmpty 
          ? [] 
          : _allProducts.where((p) => p.name.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
    });
  }

  // MODAL HIỂN THỊ THÔNG BÁO (CÓ THANH CUỘN KHI NHIỀU ĐƠN)
  void _showNotificationSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.fromLTRB(20, 15, 20, 10),
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.7, // Tối đa 70% màn hình
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 45, height: 5, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),
              const SizedBox(height: 20),
              const Text("THÔNG BÁO ĐƠN HÀNG", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF4FACFE))),
              const Divider(height: 30),
              
              if (_realOrders.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 60),
                  child: Text("Bạn chưa có thông báo nào 🔔", style: TextStyle(color: Colors.grey)),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: _realOrders.length,
                    separatorBuilder: (context, index) => const Divider(height: 1, color: Color(0xFFF1F5F9)),
                    itemBuilder: (context, index) {
                      final order = _realOrders[index];
                      Color statusColor = order.status == 'Cancelled' ? Colors.red : (order.status == 'Delivered' ? Colors.green : Colors.orange);
                      
                      return ListTile(
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.push(context, MaterialPageRoute(builder: (_) => OrderDetailPage(order: order)));
                        },
                        contentPadding: const EdgeInsets.symmetric(vertical: 5),
                        leading: CircleAvatar(
                          backgroundColor: statusColor.withOpacity(0.1),
                          child: Icon(
                            order.status == 'Cancelled' ? Icons.close : (order.status == 'Delivered' ? Icons.check : Icons.local_shipping),
                            color: statusColor, size: 20,
                          ),
                        ),
                        title: Text("Đơn hàng #${order.id.substring(0, 6).toUpperCase()}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_getNotiContent(order), style: const TextStyle(fontSize: 13, color: Colors.black87)),
                            Text("${order.createdAt.toString().split('.')[0]}", style: const TextStyle(fontSize: 10, color: Colors.grey)),
                          ],
                        ),
                        trailing: const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final String userName = auth.user?.name ?? "Khách";

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(userName),
            if (_searchQuery.isEmpty) ...[
              _buildBanner(),
              _buildSectionTitle("Siêu thú"),
              _buildProductsByIds(superPetsIds),
              _buildSectionTitle("Vừa cập bến"),
              _buildProductsByIds(newArrivalIds),
            ] else ...[
              _buildSearchGridResult(),
            ],
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(String name) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Xin chào,", style: TextStyle(color: Colors.grey, fontSize: 14)),
                  Text("$name 👋", style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                ],
              ),
              InkWell(
                onTap: _showNotificationSheet,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const CircleAvatar(
                      backgroundColor: Color(0xFFF0F0F0),
                      child: Icon(Icons.notifications_none, color: Colors.black),
                    ),
                    if (_realOrders.isNotEmpty)
                      Positioned(
                        right: -2,
                        top: -2,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                          constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                          child: Text(
                            "${_realOrders.length}",
                            style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      )
                  ],
                ),
              )
            ],
          ),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(15)),
            child: TextField(
              maxLength: 255, 
              onChanged: _onSearchChanged,
              decoration: const InputDecoration(
                counterText: "", 
                icon: Icon(Icons.search, color: Colors.grey),
                hintText: "Tìm kiếm thú cưng...",
                border: InputBorder.none,
              ),
            ),
          ),
          if (_searchQuery.isNotEmpty) _buildQuickSearchList(),
        ],
      ),
    );
  }

  // --- CÁC WIDGET PHỤ TRỢ SẢN PHẨM ---
  Widget _buildQuickSearchList() {
    if (_searchResults.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(child: Text("❌ Không tìm thấy")),
      );
    }
    return Container(
      constraints: const BoxConstraints(maxHeight: 220), 
      margin: const EdgeInsets.only(top: 5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10)],
      ),
      child: ListView.builder(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        itemCount: _searchResults.length,
        itemBuilder: (context, index) {
          final p = _searchResults[index];
          return ListTile(
            leading: ClipRRect(
              borderRadius: BorderRadius.circular(5),
              child: Image.asset('assets/images/${p.image}', width: 40, height: 40, fit: BoxFit.cover),
            ),
            title: Text(p.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            subtitle: Text(CurrencyFormatter.format(p.price), style: const TextStyle(color: Colors.red, fontSize: 12)),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailPage(productId: p.id))),
          );
        },
      ),
    );
  }

  Widget _buildSearchGridResult() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("Kết quả cho '$_searchQuery'"),
        _buildProductGrid(_searchResults),
      ],
    );
  }

  Widget _buildBanner() {
    return Container(
      height: 160,
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        image: const DecorationImage(image: AssetImage('assets/images/banner_home.png'), fit: BoxFit.cover),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
      child: Row(
        children: [
          Container(width: 4, height: 18, color: const Color(0xFF4FACFE)),
          const SizedBox(width: 8),
          Text(title.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
        ],
      ),
    );
  }

  Widget _buildProductsByIds(List<String> ids) {
    List<Product> products = _allProducts.where((p) => ids.contains(p.id)).toList();
    return _buildProductGrid(products);
  }

  Widget _buildProductGrid(List<Product> products) {
    if (products.isEmpty) return const SizedBox();
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: products.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 0.8,
      ),
      itemBuilder: (context, index) {
        final product = products[index];
        return InkWell(
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailPage(productId: product.id))),
          child: Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                    child: Image.asset('assets/images/${product.image}', fit: BoxFit.cover, width: double.infinity),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text(CurrencyFormatter.format(product.price), style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}