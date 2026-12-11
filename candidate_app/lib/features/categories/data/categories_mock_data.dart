import '../models/category_model.dart';

class CategoriesMockData {
  CategoriesMockData._();

  static const List<CategoryModel> categories = [
    CategoryModel(
      id: 'cat-1',
      name: 'Passenger Car',
      description: 'Theory exams for private cars',
    ),
    CategoryModel(
      id: 'cat-2',
      name: 'Private Motorbike',
      description: 'Theory exams for motorbikes',
    ),
    CategoryModel(
      id: 'cat-3',
      name: 'Commercial Truck',
      description: 'Theory exams for commercial trucks',
    ),
  ];
}