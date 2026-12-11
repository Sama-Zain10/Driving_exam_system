import '../models/category_model.dart';
import 'categories_mock_data.dart';

abstract class CategoriesRepository {
  Future<List<CategoryModel>> getCategories();
}

class MockCategoriesRepository implements CategoriesRepository {
  @override
  Future<List<CategoryModel>> getCategories() async {
    await Future.delayed(const Duration(milliseconds: 600));
    return CategoriesMockData.categories;
  }
}