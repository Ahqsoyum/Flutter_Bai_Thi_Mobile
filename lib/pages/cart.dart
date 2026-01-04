import 'package:bai_thi/pages/checkout_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Thêm để dùng FilteringTextInputFormatter
import 'package:firebase_database/firebase_database.dart';
import 'package:bai_thi/models/product.dart';
import 'package:bai_thi/utils/currency_formatter.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final DatabaseReference _productRef = FirebaseDatabase.instance.ref('products');

  Set<String> _selectedItems = {};
  Map<String, Product> _fetchedProducts = {};

  void _updateQuantity(String userId, String productId, int newQty) {
    int validatedQty = newQty;
    
    // Logic kiểm soát giá trị
    if (newQty < 1) validatedQty = 1; 
    if (newQty > 999) validatedQty = 999; 
    
    // Cập nhật giá trị đã chuẩn hóa lên Realtime Database
    FirebaseDatabase.instance
        .ref('carts/$userId/$productId')
        .update({'quantity': validatedQty});
  }

  void _handleFinalValidation(String userId, String productId, int currentQty) {
    // Logic: Nếu giá trị hiện tại trong DB (hoặc UI) là <= 0 hoặc không hợp lệ
    // Ở đây 'quantity' truyền vào là giá trị từ StreamBuilder
    // Nếu người dùng xóa sạch ô input hoặc nhập 0 rồi thoát ra:
    FirebaseDatabase.instance
        .ref('carts/$userId/$productId/quantity')
        .get()
        .then((snapshot) {
      if (snapshot.exists) {
        int valueInDb = int.tryParse(snapshot.value.toString()) ?? 1;
        if (valueInDb < 1) {
          _updateQuantity(userId, productId, 1);
        }
      } else {
        // Trường hợp hy hữu không tìm thấy record
        _updateQuantity(userId, productId, 1);
      }
    });
  }

  void _removeItem(String userId, String productId) {
    FirebaseDatabase.instance.ref('carts/$userId/$productId').remove();
    setState(() {
      _selectedItems.remove(productId);
      _fetchedProducts.remove(productId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final String? userId = authProvider.user?.id;

    if (userId == null) {
      return const Scaffold(
        body: Center(child: Text("⚠️ Vui lòng đăng nhập để xem giỏ hàng")),
      );
    }

    final DatabaseReference userCartRef = FirebaseDatabase.instance.ref('carts/$userId');

    return Scaffold(
      backgroundColor: const Color(0xFFF6F9FC),
      body: StreamBuilder(
        stream: userCartRef.onValue,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (!snapshot.hasData || snapshot.data!.snapshot.value == null) {
            return const Center(child: Text("Giỏ hàng trống"));
          }

          final dynamic data = snapshot.data!.snapshot.value;
          Map<dynamic, dynamic> cartData = {};

          if (data is List) {
            for (int i = 0; i < data.length; i++) {
              if (data[i] != null) cartData[i.toString()] = data[i];
            }
          } else if (data is Map) {
            cartData = data;
          }

          List<String> productIds = cartData.keys.map((e) => e.toString()).toList();

          return Column(
            children: [
              _buildSelectAllHeader(productIds),
              Expanded(
                child: ListView.builder(
                  itemCount: productIds.length,
                  itemBuilder: (context, index) {
                    String id = productIds[index];
                    int qty = cartData[id]['quantity'] ?? 1;
                    return _buildCartItem(userId, id, qty);
                  },
                ),
              ),
              _buildCheckoutSection(cartData),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSelectAllHeader(List<String> allIds) {
    bool isAllSelected = _selectedItems.length == allIds.length && allIds.isNotEmpty;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE))),
      ),
      child: Row(
        children: [
          Checkbox(
            activeColor: const Color(0xFF4FACFE),
            value: isAllSelected,
            onChanged: (val) {
              setState(() {
                if (val == true) {
                  _selectedItems = Set.from(allIds);
                } else {
                  _selectedItems.clear();
                }
              });
            },
          ),
          const Text("Chọn tất cả", style: TextStyle(fontWeight: FontWeight.w600)),
          const Spacer(),
          Text("${allIds.length} sản phẩm", style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildCartItem(String userId, String productId, int quantity) {
    return FutureBuilder<DataSnapshot>(
      future: _productRef.child(productId).get(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.value == null) return const SizedBox();

        final product = Product.fromMap(productId, Map<String, dynamic>.from(snapshot.data!.value as Map));
        _fetchedProducts[productId] = product;

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Checkbox(
                activeColor: const Color(0xFF4FACFE),
                value: _selectedItems.contains(productId),
                onChanged: (val) {
                  setState(() {
                    val == true ? _selectedItems.add(productId) : _selectedItems.remove(productId);
                  });
                },
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(
                  'assets/images/${product.image}',
                  width: 70, height: 70, fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(Icons.pets, size: 40, color: Colors.grey),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name, 
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      maxLines: 2, // Cho phép xuống tối đa 2 dòng
                      overflow: TextOverflow.ellipsis, // Nếu dài hơn nữa thì hiện ...
                    ),
                    const SizedBox(height: 5),
                    Text(
                      CurrencyFormatter.format(product.price * quantity), 
                      style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                children: [
                  Row(
                    children: [
                      // Nút Giảm
                      _buildQtyBtn(Icons.remove, () => _updateQuantity(userId, productId, quantity - 1)),
                      
                      // Ô nhập số lượng
                      // Ô nhập số lượng
                      SizedBox(
                        width: 45,
                        height: 35,
                        child: TextField(
                          keyboardType: TextInputType.number,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly, 
                            LengthLimitingTextInputFormatter(3), 
                          ],
                          decoration: InputDecoration(
                            contentPadding: EdgeInsets.zero,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5), 
                              borderSide: BorderSide.none
                            ),
                            fillColor: Colors.grey[100],
                            filled: true,
                          ),
                          controller: TextEditingController.fromValue(
                            TextEditingValue(
                              text: quantity.toString(),
                              selection: TextSelection.collapsed(offset: quantity.toString().length),
                            ),
                          ),
                          // LOGIC 1: Khi đang gõ
                          onChanged: (val) {
                            if (val.isEmpty) return; // Cho phép tạm thời để trống khi đang gõ
                            int? newQty = int.tryParse(val);
                            if (newQty != null) {
                              if (newQty > 999) newQty = 999;
                              // Nếu nhập số > 0 thì cập nhật ngay
                              if (newQty > 0) {
                                _updateQuantity(userId, productId, newQty);
                              }
                            }
                          },
                          // LOGIC 2: Khi bấm ra ngoài hoặc bấm Done trên bàn phím
                          onTapOutside: (event) {
                            FocusScope.of(context).unfocus(); // Ẩn bàn phím
                            _handleFinalValidation(userId, productId, quantity);
                          },
                          onSubmitted: (val) {
                            _handleFinalValidation(userId, productId, quantity);
                          },
                        ),
                      ),

                      // Nút Tăng
                      _buildQtyBtn(Icons.add, () => _updateQuantity(userId, productId, quantity + 1)),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.grey, size: 22),
                    onPressed: () => _removeItem(userId, productId),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  )
                ],
              )
            ],
          ),
        );
      },
    );
  }

  // Widget helper tạo nút tăng giảm
  Widget _buildQtyBtn(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(4),
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(4),
        ),
        child: Icon(icon, size: 16, color: Colors.black87),
      ),
    );
  }

  Widget _buildCheckoutSection(Map<dynamic, dynamic> cartData) {
    int totalAmount = 0;
    _selectedItems.forEach((id) {
      if (cartData.containsKey(id) && _fetchedProducts.containsKey(id)) {
        int qty = cartData[id]['quantity'] ?? 0;
        int price = _fetchedProducts[id]!.price;
        totalAmount += (qty * price);
      }
    });

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, -2))],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Tổng thanh toán:", style: TextStyle(color: Colors.grey, fontSize: 13)),
                Text(
                  CurrencyFormatter.format(totalAmount),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.redAccent),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          ElevatedButton(
            onPressed: _selectedItems.isEmpty ? null : () {
              List<Map<String, dynamic>> selectedData = [];
              for (String id in _selectedItems) {
                if (_fetchedProducts.containsKey(id)) {
                  final product = _fetchedProducts[id]!;
                  selectedData.add({
                    'id': id,
                    'name': product.name,
                    'price': product.price,
                    'quantity': cartData[id]['quantity'],
                  });
                }
              }

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CheckoutPage(
                    checkoutItems: selectedData,
                    totalAmount: totalAmount,
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4FACFE),
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text("Thanh toán", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
          ),
        ],
      ),
    );
  }
}