class OrderModel {
  final String id;
  final String userId;
  final List<dynamic> items;
  final int totalAmount;
  final String paymentMethod; 
  final Map<String, dynamic> address;
  final DateTime createdAt;
  final String status; 
  final bool isPaidConfirmed; 

  OrderModel({
    required this.id,
    required this.userId,
    required this.items,
    required this.totalAmount,
    required this.paymentMethod,
    required this.address,
    required this.createdAt,
    required this.status,
    this.isPaidConfirmed = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'items': items,
      'totalAmount': totalAmount,
      'paymentMethod': paymentMethod,
      'address': address,
      'createdAt': createdAt.toIso8601String(),
      'status': status,
      'isPaidConfirmed': isPaidConfirmed,
    };
  }

  factory OrderModel.fromMap(String id, Map<dynamic, dynamic> map) {
    return OrderModel(
      id: id,
      userId: map['userId'],
      items: map['items'],
      totalAmount: map['totalAmount'],
      paymentMethod: map['paymentMethod'],
      address: Map<String, dynamic>.from(map['address']),
      createdAt: DateTime.parse(map['createdAt']),
      status: map['status'] ?? 'Pending',
      isPaidConfirmed: map['isPaidConfirmed'] ?? false,
    );
  }
}