
import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiService {
  static const String _baseUrl =
      'https://us-central1-drivingtheoryapp-7f14d.cloudfunctions.net';

  static const Duration _timeout = Duration(seconds: 20);

  // GET: Fetch all categories
  Future<List<Map<String, dynamic>>> getCategories() async {
    final uri = Uri.parse('$_baseUrl/getCategories');

    try {
      final response = await http
          .get(
            uri,
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(_timeout);

      final data = _decodeResponse(response);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          data['message'] ?? 'Failed to load categories',
        );
      }

      if (data['success'] != true) {
        throw Exception(
          data['message'] ?? 'Could not retrieve categories',
        );
      }

      final categories = data['categories'];

      if (categories is! List) {
        throw Exception('Invalid categories response');
      }

      return categories
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
    } on http.ClientException {
      throw Exception('Could not connect to the server');
    } on FormatException {
      throw Exception('Invalid response received from the server');
    }
  }

  // POST: Create a new category
  Future<Map<String, dynamic>> createCategory({
    required String name,
    String? imageUrl,
  }) async {
    final uri = Uri.parse('$_baseUrl/createCategory');

    try {
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'name': name,
              if (imageUrl != null && imageUrl.isNotEmpty)
                'imageUrl': imageUrl,
            }),
          )
          .timeout(_timeout);

      final data = _decodeResponse(response);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          data['message'] ?? 'Failed to create category',
        );
      }

      if (data['success'] != true) {
        throw Exception(
          data['message'] ?? 'Could not create category',
        );
      }

      return data;
    } on http.ClientException {
      throw Exception('Could not connect to the server');
    } on FormatException {
      throw Exception('Invalid response received from the server');
    }
  }

  // DELETE: Delete a category
  Future<void> deleteCategory(String categoryId) async {
    final uri = Uri.parse('$_baseUrl/deleteCategory').replace(
      queryParameters: {'categoryId': categoryId},
    );

    try {
      final response = await http
          .delete(
            uri,
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(_timeout);

      final data = _decodeResponse(response);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          data['message'] ?? 'Failed to delete category',
        );
      }

      if (data['success'] != true) {
        throw Exception(
          data['message'] ?? 'Could not delete category',
        );
      }
    } on http.ClientException {
      throw Exception('Could not connect to the server');
    } on FormatException {
      throw Exception('Invalid response received from the server');
    }
  }

  // Decode API response safely
  Map<String, dynamic> _decodeResponse(http.Response response) {
    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid server response');
    }

    return decoded;
  }
}
