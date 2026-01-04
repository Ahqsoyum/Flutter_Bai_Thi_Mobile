class Address {
  final String id;
  final String name;
  final String phone;
  final String city;      // Tỉnh
  final String district;  // Huyện
  final String ward;      // Xã
  final String detail;    // Số nhà/Tên đường
  final bool isDefault;

  Address({
    required this.id, required this.name, required this.phone,
    required this.city, required this.district, required this.ward,
    required this.detail, this.isDefault = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name, 'phone': phone, 'city': city,
      'district': district, 'ward': ward, 'detail': detail,
      'isDefault': isDefault,
    };
  }

  factory Address.fromMap(String id, Map<dynamic, dynamic> map) {
    return Address(
      id: id,
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      city: map['city'] ?? '',
      district: map['district'] ?? '',
      ward: map['ward'] ?? '',
      detail: map['detail'] ?? '',
      isDefault: map['isDefault'] ?? false,
    );
  }
}