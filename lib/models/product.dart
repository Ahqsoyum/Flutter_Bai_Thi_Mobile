class Product {
  final String id;
  final String name;
  final int price;
  final String image;
  final int categoryId;
  final Map<String, String> miniImg;
  final String description;
  final String habitat;
  final String lifespan;
  final String personality;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.image,
    required this.categoryId,
    required this.miniImg,
    required this.description,
    required this.habitat,
    required this.lifespan,
    required this.personality,
  });

  factory Product.fromMap(String id, Map<String, dynamic> map) {
    return Product(
      id: id,
      name: map['name'] ?? 'Không có tên',
      price: map['price'] ?? 0,
      image: map['image'] ?? '',
      categoryId: map['category_id'] ?? 0,
      miniImg: parseMiniImg(map['mini_img']),
      description: map['description'] ?? 'Đang cập nhật mô tả...',
      habitat: map['habitat'] ?? 'Đang cập nhật...',
      lifespan: map['lifespan'] ?? 'Đang cập nhật...',
      personality: map['personality'] ?? 'Đang cập nhật...',
    );
  }

  static Map<String, String> parseMiniImg(dynamic data) {
    final Map<String, String> result = {};
    if (data == null) return result;
    if (data is Map) {
      data.forEach((key, value) {
        if (value != null) result[key.toString()] = value.toString();
      });
    }
    if (data is List) {
      for (int i = 0; i < data.length; i++) {
        if (data[i] != null) result[i.toString()] = data[i].toString();
      }
    }
    return result;
  }
}