
import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiService {
  // Firebase Emulator URL for Android Emulator.
  static const String _baseUrl =
      'http://10.0.2.2:5001/drivingtheoryapp-7f14d/us-central1';

static const Duration _timeout = Duration(seconds: 45);
  // ==================== CATEGORIES ====================

  Future<List<Map<String, dynamic>>> getCategories() async {
    final uri = Uri.parse('$_baseUrl/getCategories');

    try {
      final response = await http
          .get(uri, headers: {'Content-Type': 'application/json'})
          .timeout(_timeout);

      final data = _decodeResponse(response);
      _checkResponse(response, data, 'Failed to load categories');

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
      _checkResponse(response, data, 'Failed to create category');

      return data;
    } on http.ClientException {
      throw Exception('Could not connect to the server');
    } on FormatException {
      throw Exception('Invalid response received from the server');
    }
  }
  Future<void> updateCategory({
    required String categoryId,
    required String name,
    String? imageUrl,
  }) async {
    final uri = Uri.parse('$_baseUrl/updateCategory').replace(
      queryParameters: {'categoryId': categoryId},
    );

    try {
      final response = await http
          .put(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'name': name,
              if (imageUrl != null) 'imageUrl': imageUrl,
            }),
          )
          .timeout(_timeout);

      final data = _decodeResponse(response);
      _checkResponse(response, data, 'Failed to update category');
    } on http.ClientException {
      throw Exception('Could not connect to the server');
    } on FormatException {
      throw Exception('Invalid response received from the server');
    }
  }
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
      _checkResponse(response, data, 'Failed to delete category');
    } on http.ClientException {
      throw Exception('Could not connect to the server');
    } on FormatException {
      throw Exception('Invalid response received from the server');
    }
  }

  // ==================== EXAMS ====================

  Future<List<Map<String, dynamic>>> getExams({
    String? categoryId,
  }) async {
    var uri = Uri.parse('$_baseUrl/getExams');

    if (categoryId != null && categoryId.isNotEmpty) {
      uri = uri.replace(
        queryParameters: {'categoryId': categoryId},
      );
    }

    try {
      final response = await http
          .get(uri, headers: {'Content-Type': 'application/json'})
          .timeout(_timeout);

      final data = _decodeResponse(response);
      _checkResponse(response, data, 'Failed to load exams');

      final exams = data['exams'];

      if (exams is! List) {
        throw Exception('Invalid exams response');
      }

      return exams
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
    } on http.ClientException {
      throw Exception('Could not connect to the server');
    } on FormatException {
      throw Exception('Invalid response received from the server');
    }
  }

  Future<String> createExam({
    required String title,
    required String categoryId,
    required DateTime examDate,
    required int durationMinutes,
    required bool showFinalScore,
  }) async {
    final uri = Uri.parse('$_baseUrl/createExam');

    try {
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'title': title,
              'categoryId': categoryId,
              'examDate': examDate.toIso8601String(),
              'durationMinutes': durationMinutes,
              'showFinalScore': showFinalScore,
            }),
          )
          .timeout(_timeout);

      final data = _decodeResponse(response);
      _checkResponse(response, data, 'Failed to create exam');

      final examId = data['examId'];

      if (examId is! String || examId.isEmpty) {
        throw Exception('Invalid exam ID received from server');
      }

      return examId;
    } on http.ClientException {
      throw Exception('Could not connect to the server');
    } on FormatException {
      throw Exception('Invalid response received from the server');
    }
  }

  Future<void> updateExam({
    required String examId,
    String? title,
    String? categoryId,
    DateTime? examDate,
    int? durationMinutes,
    bool? showFinalScore,
  }) async {
    final uri = Uri.parse('$_baseUrl/updateExam');

    final body = <String, dynamic>{
      'examId': examId,
      if (title != null) 'title': title,
      if (categoryId != null) 'categoryId': categoryId,
      if (examDate != null) 'examDate': examDate.toIso8601String(),
      if (durationMinutes != null) 'durationMinutes': durationMinutes,
      if (showFinalScore != null) 'showFinalScore': showFinalScore,
    };

    try {
      final response = await http
          .patch(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(_timeout);

      final data = _decodeResponse(response);
      _checkResponse(response, data, 'Failed to update exam');
    } on http.ClientException {
      throw Exception('Could not connect to the server');
    } on FormatException {
      throw Exception('Invalid response received from the server');
    }
  }

  Future<void> deleteExam(String examId) async {
    final uri = Uri.parse('$_baseUrl/deleteExam').replace(
      queryParameters: {'examId': examId},
    );

    try {
      final response = await http
          .delete(
            uri,
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(_timeout);

      final data = _decodeResponse(response);
      _checkResponse(response, data, 'Failed to delete exam');
    } on http.ClientException {
      throw Exception('Could not connect to the server');
    } on FormatException {
      throw Exception('Invalid response received from the server');
    }
  }

  // ==================== QUESTIONS ====================

  Future<List<Map<String, dynamic>>> getQuestions(
    String examId,
  ) async {
    final uri = Uri.parse('$_baseUrl/getQuestionsWithAnswers').replace(
      queryParameters: {'examId': examId},
    );

    try {
      final response = await http
          .get(uri, headers: {'Content-Type': 'application/json'})
          .timeout(_timeout);

      final data = _decodeResponse(response);
      _checkResponse(response, data, 'Failed to load questions');

      final questions = data['questions'];

      if (questions is! List) {
        throw Exception('Invalid questions response');
      }

      return questions
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
    } on http.ClientException {
      throw Exception('Could not connect to the server');
    } on FormatException {
      throw Exception('Invalid response received from the server');
    }
  }

  Future<String> addQuestion({
    required String examId,
    required String questionText,
    required bool correctAnswer,
    required int order,
  }) async {
    final uri = Uri.parse('$_baseUrl/addQuestion');

    try {
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'examId': examId,
              'questionText': questionText,
              'correctAnswer': correctAnswer,
              'order': order,
            }),
          )
          .timeout(_timeout);

      final data = _decodeResponse(response);
      _checkResponse(response, data, 'Failed to add question');

      final questionId = data['questionId'];

      if (questionId is! String || questionId.isEmpty) {
        throw Exception('Invalid question ID received from server');
      }

      return questionId;
    } on http.ClientException {
      throw Exception('Could not connect to the server');
    } on FormatException {
      throw Exception('Invalid response received from the server');
    }
  }

  Future<void> updateQuestion({
    required String examId,
    required String questionId,
    required String questionText,
    required bool correctAnswer,
    required int order,
  }) async {
    final uri = Uri.parse('$_baseUrl/updateQuestion');

    try {
      final response = await http
          .patch(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'examId': examId,
              'questionId': questionId,
              'questionText': questionText,
              'correctAnswer': correctAnswer,
              'order': order,
            }),
          )
          .timeout(_timeout);

      final data = _decodeResponse(response);
      _checkResponse(response, data, 'Failed to update question');
    } on http.ClientException {
      throw Exception('Could not connect to the server');
    } on FormatException {
      throw Exception('Invalid response received from the server');
    }
  }

  Future<void> deleteQuestion({
    required String examId,
    required String questionId,
  }) async {
    final uri = Uri.parse('$_baseUrl/deleteQuestion').replace(
      queryParameters: {
        'examId': examId,
        'questionId': questionId,
      },
    );

    try {
      final response = await http
          .delete(
            uri,
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(_timeout);

      final data = _decodeResponse(response);
      _checkResponse(response, data, 'Failed to delete question');
    } on http.ClientException {
      throw Exception('Could not connect to the server');
    } on FormatException {
      throw Exception('Invalid response received from the server');
    }
  }

  // ==================== MONITORING ====================

  Future<Map<String, dynamic>> getExamMonitoringSessions({
    required String examId,
    int pageSize = 50,
    String? cursor,
  }) async {
    final queryParameters = <String, String>{
      'examId': examId,
      'pageSize': pageSize.toString(),
      if (cursor != null && cursor.isNotEmpty) 'cursor': cursor,
    };

    final uri = Uri.parse(
      '$_baseUrl/getExamMonitoringSessions',
    ).replace(queryParameters: queryParameters);

    try {
      final response = await http
          .get(
            uri,
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(_timeout);

      final data = _decodeResponse(response);

      _checkResponse(
        response,
        data,
        'Failed to load monitoring sessions',
      );

      final sessions = data['sessions'];

      if (sessions is! List) {
        throw Exception('Invalid monitoring sessions response');
      }

      return {
        'sessions': sessions
            .map((item) => Map<String, dynamic>.from(item as Map))
            .toList(),
        'nextCursor': data['nextCursor'],
      };
    } on http.ClientException {
      throw Exception('Could not connect to the server');
    } on FormatException {
      throw Exception('Invalid response received from the server');
    }
  }

  Future<Map<String, dynamic>> getExamMonitoringSession({
    required String sessionId,
  }) async {
    final uri = Uri.parse(
      '$_baseUrl/getExamMonitoringSession',
    ).replace(
      queryParameters: {'sessionId': sessionId},
    );

    try {
      final response = await http
          .get(
            uri,
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(_timeout);

      final data = _decodeResponse(response);

      _checkResponse(
        response,
        data,
        'Failed to load monitoring session',
      );

      final session = data['session'];

      if (session is! Map) {
        throw Exception('Invalid monitoring session response');
      }

      return Map<String, dynamic>.from(session);
    } on http.ClientException {
      throw Exception('Could not connect to the server');
    } on FormatException {
      throw Exception('Invalid response received from the server');
    }
  }

  // ==================== NOTIFICATIONS ====================

  Future<List<Map<String, dynamic>>> getAllNotifications({
    int limit = 50,
    bool? isRead,
  }) async {
    final queryParameters = <String, String>{
      'limit': limit.toString(),
      if (isRead != null) 'isRead': isRead.toString(),
    };

    final uri = Uri.parse(
      '$_baseUrl/getAllExaminerNotifications',
    ).replace(queryParameters: queryParameters);

    try {
      final response = await http
          .get(
            uri,
            headers: {'Content-Type': 'application/json'},
          )
          .timeout(_timeout);

      final data = _decodeResponse(response);
      _checkResponse(response, data, 'Failed to load notifications');

      final notifications = data['notifications'];

      if (notifications is! List) {
        throw Exception('Invalid notifications response');
      }

      return notifications
          .map((item) => Map<String, dynamic>.from(item as Map))
          .toList();
    } on http.ClientException {
      throw Exception('Could not connect to the server');
    } on FormatException {
      throw Exception('Invalid response received from the server');
    }
  }

  Future<void> markNotificationAsRead({
    required String examId,
    required String notificationId,
  }) async {
    final uri = Uri.parse('$_baseUrl/markNotificationAsRead');

    try {
      final response = await http
          .patch(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'examId': examId,
              'notificationId': notificationId,
            }),
          )
          .timeout(_timeout);

      final data = _decodeResponse(response);
      _checkResponse(response, data, 'Failed to mark notification as read');
    } on http.ClientException {
      throw Exception('Could not connect to the server');
    } on FormatException {
      throw Exception('Invalid response received from the server');
    }
  }

  // ==================== HELPERS ====================

  Map<String, dynamic> _decodeResponse(http.Response response) {
    print('========== API DEBUG ==========');
    print('Request URL: ${response.request?.url}');
    print('Status Code: ${response.statusCode}');
    print('Response Body: ${response.body}');
    print('================================');

    if (response.body.isEmpty) {
      throw const FormatException('Server returned an empty response');
    }

    final dynamic decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid server response');
    }

    return decoded;
  }

  void _checkResponse(
    http.Response response,
    Map<String, dynamic> data,
    String defaultMessage,
  ) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        data['message'] ?? '$defaultMessage (HTTP ${response.statusCode})',
      );
    }

    if (data['success'] != true) {
      throw Exception(data['message'] ?? defaultMessage);
    }
  }
}
