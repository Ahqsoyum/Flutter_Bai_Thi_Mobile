import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

import '../models/category.dart';
import '../models/product.dart';
import '../utils/currency_formatter.dart';
import '../pages/product_detail.dart';

class CategoryPage extends StatefulWidget {
  const CategoryPage({super.key});

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  final _categoryRef = FirebaseDatabase.instance.ref('categories');
  final _productRef = FirebaseDatabase.instance.ref('products');

  String? selectedParentId;
  String? selectedCategoryId;

  List<Category> parents = [];
  List<Category> children = [];

  @override
  void initState() {
    super.initState();
    _loadParentCategories();
  }

  /// Chuyển đổi Firebase data sang Map an toàn
  Map<String, dynamic> _convertToMap(Object? value) {
    if (value == null) return {};
    if (value is List) {
      return value.asMap().map((key, val) => MapEntry(key.toString(), val));
    }
    return Map<String, dynamic>.from(value as Map);
  }

  Future<void> _loadParentCategories() async {
    final snap = await _categoryRef.get();
    if (!snap.exists) return;

    final data = _convertToMap(snap.value);

    // KIỂM TRA MOUNTED TRƯỚC KHI SETSTATE
    if (!mounted) return;

    setState(() {
      parents = data.entries
          .where((e) => e.value != null)
          .map((e) => Category.fromMap(
                e.key,
                Map<String, dynamic>.from(e.value),
              ))
          .where((c) => c.parentId == 0)
          .toList();

      if (parents.isNotEmpty) {
        selectedParentId = parents.first.id;
        selectedCategoryId = parents.first.id;
        _loadChildren(parents.first.id);
      }
    });
  }

  Future<void> _loadChildren(String parentId) async {
    final snap = await _categoryRef.get();
    if (!snap.exists) return;

    final data = _convertToMap(snap.value);

    // KIỂM TRA MOUNTED TRƯỚC KHI SETSTATE
    if (!mounted) return;

    setState(() {
      children = data.entries
          .where((e) => e.value != null)
          .map((e) => Category.fromMap(
                e.key,
                Map<String, dynamic>.from(e.value),
              ))
          .where((c) => c.parentId.toString() == parentId)
          .toList();

      if (children.isNotEmpty) {
        selectedCategoryId = children.first.id;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildParentTabs(),
        if (children.isNotEmpty) _buildChildrenTabs(),
        Expanded(child: _buildProductList()),
      ],
    );
  }

  /// ===== PARENT CATEGORY =====
  Widget _buildParentTabs() {
    if (parents.isEmpty) {
      return const LinearProgressIndicator();
    }

    return SizedBox(
      height: 60,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        itemCount: parents.length,
        itemBuilder: (context, index) {
          final c = parents[index];
          final isSelected = selectedParentId == c.id;

          return GestureDetector(
            onTap: () {
              if (!mounted) return;
              setState(() {
                selectedParentId = c.id;
                selectedCategoryId = c.id;
                children.clear();
              });
              _loadChildren(c.id);
            },
            child: Container(
              margin: const EdgeInsets.only(right: 10, top: 10, bottom: 5),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF4FACFE) : Colors.grey[200],
                borderRadius: BorderRadius.circular(25),
              ),
              alignment: Alignment.center,
              child: Text(
                c.name,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.black,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// ===== CHILD CATEGORY =====
  Widget _buildChildrenTabs() {
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: children.length,
        itemBuilder: (context, index) {
          final c = children[index];
          final isSelected = selectedCategoryId == c.id;

          return GestureDetector(
            onTap: () {
              if (mounted) {
                setState(() => selectedCategoryId = c.id);
              }
            },
            child: Container(
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 18),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF4FACFE) : Colors.white,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(
                  color: const Color(0xFF4FACFE),
                  width: 1.5,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                c.name,
                style: TextStyle(
                  color: isSelected ? Colors.white : const Color(0xFF4FACFE),
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  fontSize: 13,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// ===== PRODUCT GRID =====
  Widget _buildProductList() {
    if (selectedCategoryId == null) {
      return const Center(child: Text('Chọn danh mục'));
    }

    return FutureBuilder<DataSnapshot>(
      future: _productRef.get(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.value == null) {
          return const Center(child: CircularProgressIndicator());
        }

        final data = _convertToMap(snapshot.data!.value);

        final products = data.entries
            .where((e) => e.value != null)
            .map((e) => Product.fromMap(
                  e.key,
                  Map<String, dynamic>.from(e.value),
                ))
            .where((p) => p.categoryId.toString() == selectedCategoryId)
            .toList();

        if (products.isEmpty) {
          return const Center(child: Text('Không có sản phẩm'));
        }

        return GridView.builder(
          padding: const EdgeInsets.all(12),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.75,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemCount: products.length,
          itemBuilder: (context, i) {
            final p = products[i];

            return InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProductDetailPage(productId: p.id),
                  ),
                );
              },
              child: Card(
                clipBehavior: Clip.antiAlias,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Image.asset(
                        'assets/images/${p.image}',
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Center(child: Icon(Icons.broken_image));
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            CurrencyFormatter.format(p.price),
                            style: const TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}