import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../data/models/category_model.dart';
import '../../../../core/network/api_service.dart';

class CategoriesProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<CategoryModel> _categories = [];

  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;

  List<CategoryModel> get categories =>
      List.unmodifiable(_categories);

  bool get isLoading => _isLoading;

  bool get isSaving => _isSaving;

  String? get errorMessage => _errorMessage;

  Future<void> fetchCategories() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final data = await _apiService.getCategories();

      _categories = data
          .map((item) => CategoryModel.fromJson(item))
          .toList();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String> _uploadCategoryImage(String imagePath) async {
    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/qwlngajc/image/upload',
    );

    final request = http.MultipartRequest('POST', uri);

    request.fields['upload_preset'] = 'driving_categories';

    request.files.add(
      await http.MultipartFile.fromPath('file', imagePath),
    );

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode != 200) {
      throw Exception(
        'Cloudinary upload failed: ${response.body}',
      );
    }

    final responseData = jsonDecode(response.body);

    final imageUrl = responseData['secure_url'];

    if (imageUrl == null || imageUrl.toString().isEmpty) {
      throw Exception('Cloudinary did not return an image URL');
    }

    return imageUrl.toString();
  }

  Future<void> addCategory(
    String name,
    String? imagePath,
  ) async {
    if (_isSaving) {
      throw Exception('Another category operation is in progress');
    }

    _isSaving = true;
    notifyListeners();

    try {
      String? imageUrl;

      if (imagePath != null && imagePath.isNotEmpty) {
        imageUrl = await _uploadCategoryImage(imagePath);
      }

      await _apiService.createCategory(
        name: name,
        imageUrl: imageUrl,
      );

      await fetchCategories();

      if (_errorMessage != null) {
        throw Exception(_errorMessage);
      }
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  // Local update only. Backend update endpoint is not available yet.
  void updateCategory({
    required String id,
    required String name,
    String? imagePath,
    bool removeImage = false,
  }) {
    final index = _categories.indexWhere((c) => c.id == id);

    if (index == -1) return;

    final oldCategory = _categories[index];

    _categories[index] = CategoryModel(
      id: oldCategory.id,
      name: name,
      imagePath: removeImage ? null : (imagePath ?? oldCategory.imagePath),
      imageUrl: (removeImage || imagePath != null)
          ? null
          : oldCategory.imageUrl,
    );

    notifyListeners();
  }

  Future<void> removeCategory(String id) async {
    if (_isSaving) {
      throw Exception('Another category operation is in progress');
    }

    _isSaving = true;
    notifyListeners();

    try {
      await _apiService.deleteCategory(id);

      _categories.removeWhere((category) => category.id == id);
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}