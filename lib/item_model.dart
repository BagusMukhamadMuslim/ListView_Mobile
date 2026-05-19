class ItemModel {
  final String id;
  final String name;
  final String description;
  final String category;
  final String imageBase64;

  ItemModel({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.imageBase64,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': category,
      'imageBase64': imageBase64,
    };
  }

  factory ItemModel.fromMap(Map<String, dynamic> map) {
    return ItemModel(
      id: map['id'],
      name: map['name'],
      description: map['description'],
      category: map['category'],
      imageBase64: map['imageBase64'] ?? '',
    );
  }
}
