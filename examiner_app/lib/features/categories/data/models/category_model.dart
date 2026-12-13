
class CategoryModel {
  final String id;
  final String name;
  final String? imagePath;
  final String? imageUrl;

  const CategoryModel({
    required this.id,
    required this.name,
    this.imagePath,
    this.imageUrl,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      imageUrl: json['imageUrl']?.toString(),
    );
  }
}
