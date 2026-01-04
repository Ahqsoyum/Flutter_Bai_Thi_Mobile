class User {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String password;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.password,
  });

  factory User.fromFirestore(String id, Map<String, dynamic> data) {
    return User(
      id: id,
      name: data['name'] ?? '',  
      email: data['mail'] ?? '', 
      phone: data['phone'] ?? '',
      password: data['password'] ?? '',
    );
  }
  
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'mail': email,
      'phone': phone,
      'password': password,
    };
  }
}