import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:bai_thi/models/product.dart';
import 'package:bai_thi/utils/currency_formatter.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class ProductDetailPage extends StatefulWidget {
  final String productId;
  const ProductDetailPage({super.key, required this.productId});

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  static const Color primaryBlue = Color(0xFF4FACFE);
  static const Color darkText = Color(0xFF1A1A1A);
  static const Color subText = Color(0xFF666666);
  static const Color bgSoft = Color(0xFFF6F9FC);

  final DatabaseReference _productRef = FirebaseDatabase.instance.ref('products');
  int _currentImageIndex = 0;

  // Logic thêm vào giỏ hàng giữ nguyên
  void _addToCart(String productId) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userId = authProvider.user?.id;

    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("⚠️ Vui lòng đăng nhập để thêm vào giỏ hàng")),
      );
      return;
    }

    final ref = FirebaseDatabase.instance.ref('carts/$userId').child(productId);
    final snapshot = await ref.get();

    if (snapshot.exists) {
      final currentQty = (snapshot.child('quantity').value as int? ?? 0);
      await ref.update({'quantity': currentQty + 1});
    } else {
      await ref.set({'quantity': 1});
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Đã thêm vào giỏ hàng")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Chi tiết sản phẩm"),
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(12),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8)],
        ),
        child: SizedBox(
          height: 50,
          child: ElevatedButton.icon(
            icon: const Icon(Icons.shopping_cart, color: Colors.white),
            label: const Text(
              "Thêm vào giỏ hàng",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryBlue,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () => _addToCart(widget.productId),
          ),
        ),
      ),
      body: FutureBuilder<DataSnapshot>(
        future: _productRef.child(widget.productId).get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.value == null) {
            return const Center(child: Text("❌ Không tìm thấy dữ liệu sản phẩm"));
          }

          final product = Product.fromMap(
            widget.productId,
            Map<String, dynamic>.from(snapshot.data!.value as Map),
          );

          final List<String> images = [
            if (product.image.trim().isNotEmpty) product.image.trim(),
            ...product.miniImg.values
                .where((e) => e.toString().trim().isNotEmpty)
                .map((e) => e.toString().trim()),
          ];
          if (images.isEmpty) images.add('no_image.png');

          return SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 30),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildImageGallery(images),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(product.name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: darkText)),
                      const SizedBox(height: 8),
                      Text(CurrencyFormatter.format(product.price), style: const TextStyle(fontSize: 22, color: Colors.redAccent, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 24),
                      const Text("Thông tin chi tiết", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      
                      // CẬP NHẬT: Logic hiển thị thông tin theo Category ID
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(color: bgSoft, borderRadius: BorderRadius.circular(12)),
                        child: Column(
                          children: [
                            if (product.categoryId < 10) ...[
                              // Nhóm Vật sống (Kiến, Bò sát...)
                              _buildInfoRow(Icons.timelapse, "Tuổi thọ", product.lifespan),
                              _buildInfoRow(Icons.public, "Nơi sống", product.habitat),
                              _buildInfoRow(Icons.pets, "Tính cách", product.personality),
                            ] 
                            else if (product.categoryId >= 11 && product.categoryId <= 18) ...[
                              // Nhóm Phụ kiện
                              _buildInfoRow(Icons.build_circle, "Loại", "Phụ kiện nuôi"),
                              _buildInfoRow(Icons.inventory_2, "Chất liệu", "Cao cấp, bền bỉ"),
                              _buildInfoRow(Icons.straighten, "Kích thước", "Tiêu chuẩn"),
                            ] 
                            else if (product.categoryId == 19) ...[
                              // Nhóm Vật phẩm bổ sung
                              _buildInfoRow(Icons.event_available, "Hạn sử dụng", "12 tháng (NSX)"),
                              _buildInfoRow(Icons.sanitizer, "Thành phần", "Tự nhiên, an toàn"),
                              _buildInfoRow(Icons.ac_unit, "Bảo quản", "Nơi thoáng mát"),
                            ]
                            else ...[
                              _buildInfoRow(Icons.info_outline, "Danh mục", "Sản phẩm khác"),
                            ],
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 24),
                      const Text("Mô tả sản phẩm", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(color: bgSoft, borderRadius: BorderRadius.circular(12)),
                        child: Text(product.description, style: const TextStyle(fontSize: 15, height: 1.5, color: Color(0xFF444444))),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildImageGallery(List<String> images) {
    final bool hasMultiple = images.length > 1;
    return Stack(
      alignment: Alignment.center,
      children: [
        Image.asset(
          'assets/images/${images[_currentImageIndex]}',
          width: double.infinity,
          height: 320,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            height: 320,
            color: Colors.grey[200],
            child: const Icon(Icons.image_not_supported, size: 80, color: Colors.grey),
          ),
        ),
        if (hasMultiple)
          Positioned(
            left: 10,
            child: _arrowBtn(Icons.chevron_left, () {
              setState(() => _currentImageIndex = (_currentImageIndex - 1 + images.length) % images.length);
            }),
          ),
        if (hasMultiple)
          Positioned(
            right: 10,
            child: _arrowBtn(Icons.chevron_right, () {
              setState(() => _currentImageIndex = (_currentImageIndex + 1) % images.length);
            }),
          ),
      ],
    );
  }

  Widget _arrowBtn(IconData icon, VoidCallback onTap) {
    return CircleAvatar(
      backgroundColor: Colors.white.withOpacity(0.7),
      child: IconButton(icon: Icon(icon, color: Colors.black87), onPressed: onTap),
    );
  }

  Widget _buildInfoRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: primaryBlue),
          const SizedBox(width: 12),
          SizedBox(width: 100, child: Text(title, style: const TextStyle(fontWeight: FontWeight.w600))),
          Expanded(child: Text(value, style: const TextStyle(color: subText))),
        ],
      ),
    );
  }
}