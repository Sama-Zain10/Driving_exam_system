class CategoryModel {
  final String id;
  final String name;
  final String? imageUrl;
  final String description;

  const CategoryModel({
    required this.id,
    required this.name,
    this.imageUrl,
    this.description = '',
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as String,
      name: json['name'] as String,
      imageUrl: json['imageUrl'] as String?,
      description: (json['description'] as String?) ?? '',
    );
  }
}