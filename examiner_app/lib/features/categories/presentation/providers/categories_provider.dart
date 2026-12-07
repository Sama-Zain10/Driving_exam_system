import 'package:flutter/foundation.dart';
import '../../data/models/category_model.dart';

class CategoriesProvider extends ChangeNotifier {
  final List<CategoryModel> _categories = [
    const CategoryModel(id: '1', name: 'Private Motorbike'),
    const CategoryModel(id: '2', name: 'Commercial Truck'),
    const CategoryModel(id: '3', name: 'Passenger Car'),
  ];

  List<CategoryModel> get categories => List.unmodifiable(_categories);

  void addCategory(String name, String? imagePath) {
    _categories.add(CategoryModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      imagePath: imagePath,
    ));
    notifyListeners();
  }

  void removeCategory(String id) {
    _categories.removeWhere((c) => c.id == id);
    notifyListeners();
  }
}