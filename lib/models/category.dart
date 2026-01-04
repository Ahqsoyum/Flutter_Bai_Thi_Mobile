class Category {
  final String id;
  final String name;
  final int parentId;

  Category({required this.id, required this.name, required this.parentId});

  factory Category.fromMap(String id, Map<dynamic, dynamic> data) {
    return Category(
      id: id,
      name: data['name'] ?? '',
      parentId: data['parent_id'] == null 
          ? 0 
          : int.tryParse(data['parent_id'].toString()) ?? 0,
    );
  }
}