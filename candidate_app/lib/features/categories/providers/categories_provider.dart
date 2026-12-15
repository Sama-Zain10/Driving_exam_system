
import 'package:flutter/foundation.dart';

import '../data/categories_repository.dart';
import '../models/category_model.dart';

class CategoriesProvider extends ChangeNotifier {
  CategoriesProvider({CategoriesRepository? repository})
      : _repository = repository ?? MockCategoriesRepository();

  final CategoriesRepository _repository;

  List<CategoryModel> _categories = [];
  bool _isLoading = false;
  bool _isRefreshing = false;
  String? _error;

  List<CategoryModel> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadCategories() async {
    if (_isLoading || _isRefreshing) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _categories = await _repository.getCategories();
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> refreshCategories() async {
    if (_isLoading || _isRefreshing) return;

    _isRefreshing = true;

    try {
      _categories = await _repository.getCategories();
      _error = null;
    } catch (e) {
      if (_categories.isEmpty) {
        _error = e.toString();
      }
    }

    _isRefreshing = false;
    notifyListeners();
  }
}
