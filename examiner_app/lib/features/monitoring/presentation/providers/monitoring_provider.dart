import 'package:flutter/foundation.dart';

import '../../../../core/network/api_service.dart';
import '../../data/models/candidate_session_model.dart';

class MonitoringProvider extends ChangeNotifier {
  final int totalQuestions;
  final int durationMinutes;

  final ApiService _apiService = ApiService();

  final List<CandidateSession> _sessions = [];

  bool isLoading = false;
  bool _disposed = false;
  String? errorMessage;
  String? nextCursor;

  MonitoringProvider({
    required this.totalQuestions,
    required this.durationMinutes,
  });

  List<CandidateSession> get sessions =>
      List.unmodifiable(_sessions);

  int get inProgressCount => _sessions
      .where((s) => s.status == CandidateStatus.inProgress)
      .length;

  int get finishedCount => _sessions
      .where((s) => s.status == CandidateStatus.finished)
      .length;

  int get disconnectedCount => _sessions
      .where((s) => s.status == CandidateStatus.disconnected)
      .length;

  bool get hasSessions => _sessions.isNotEmpty;

  bool get hasMore => nextCursor != null && nextCursor!.isNotEmpty;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  // Don't notify after the screen is closed.
  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  // Load monitoring sessions from the backend.
  Future<void> loadSessions(
    String examId, {
    bool loadMore = false,
  }) async {
    if (isLoading) return;

    if (loadMore && !hasMore) return;

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.getExamMonitoringSessions(
        examId: examId,
        pageSize: 50,
        cursor: loadMore ? nextCursor : null,
      );

      final rawSessions = response['sessions'];

      if (rawSessions is! List) {
        throw Exception('Invalid sessions response from server.');
      }

      final loadedSessions = rawSessions
          .whereType<Map<String, dynamic>>()
          .map(_mapSession)
          .toList();

      if (loadMore) {
        for (final session in loadedSessions) {
          final index = _sessions.indexWhere(
            (item) => item.id == session.id,
          );

          if (index == -1) {
            _sessions.add(session);
          } else {
            _sessions[index] = session;
          }
        }
      } else {
        _sessions
          ..clear()
          ..addAll(loadedSessions);
      }

      nextCursor = response['nextCursor']?.toString();
      if (nextCursor == 'null' || nextCursor?.isEmpty == true) {
        nextCursor = null;
      }
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Convert backend session data into CandidateSession.
  CandidateSession _mapSession(Map<String, dynamic> data) {
    final candidate = data['candidate'];
    final candidateName = candidate is Map
        ? candidate['name']?.toString()
        : null;

    return CandidateSession(
      id: data['sessionId']?.toString() ?? '',
      name: candidateName == null || candidateName.isEmpty
          ? 'Unknown candidate'
          : candidateName,
      answered: _toInt(data['answeredCount']),
      correct: 0,
      total: _toInt(data['totalQuestions'], fallback: totalQuestions),
      remainingSeconds: _toInt(data['remainingSeconds']),
      status: _mapStatus(data['status']?.toString()),
    );
  }

  CandidateStatus _mapStatus(String? status) {
    switch (status) {
      case 'active':
        return CandidateStatus.inProgress;

      case 'completed':
        return CandidateStatus.finished;

      case 'expired':
      case 'abandoned':
        return CandidateStatus.disconnected;

      default:
        return CandidateStatus.disconnected;
    }
  }

  int _toInt(dynamic value, {int fallback = 0}) {
    if (value is int) return value;
    if (value is num) return value.toInt();

    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }

  // Load details for a specific candidate session.
  Future<Map<String, dynamic>?> loadSessionDetails(
    String sessionId,
  ) async {
    try {
      final response = await _apiService.getExamMonitoringSession(
        sessionId: sessionId,
      );

      final session = response['session'];

      if (session is Map<String, dynamic>) {
        return session;
      }

      errorMessage = 'Invalid session details response.';
      notifyListeners();
      return null;
    } catch (e) {
      errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  // Add or update a candidate session.
  void updateSession(CandidateSession session) {
    final index = _sessions.indexWhere((s) => s.id == session.id);

    if (index == -1) {
      _sessions.add(session);
    } else {
      _sessions[index] = session;
    }

    notifyListeners();
  }

  // Replace all sessions.
  void setSessions(List<CandidateSession> sessions) {
    _sessions
      ..clear()
      ..addAll(sessions);

    notifyListeners();
  }

  // Remove a candidate session.
  void removeSession(String sessionId) {
    _sessions.removeWhere((s) => s.id == sessionId);
    notifyListeners();
  }

  // Clear all monitoring data.
  void clearSessions() {
    _sessions.clear();
    nextCursor = null;
    errorMessage = null;
    notifyListeners();
  }
}