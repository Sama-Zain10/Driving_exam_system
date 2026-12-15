import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/network/api_service.dart';
import '../../data/models/candidate_session_model.dart';

class MonitoringProvider extends ChangeNotifier {
  final int totalQuestions;
  final int durationMinutes;

  final ApiService _apiService = ApiService();

  final List<CandidateSession> _sessions = [];

  bool isLoading = false;
  String? errorMessage;
  String? nextCursor;

  Timer? _timer;
  bool _disposed = false;

  MonitoringProvider({
    required this.totalQuestions,
    required this.durationMinutes,
  });

  List<CandidateSession> get sessions => List.unmodifiable(_sessions);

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

  // Auto-refresh every 5 seconds.
  void startPolling(String examId) {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      loadSessions(examId, silent: true);
    });
  }

  void stopPolling() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  // Load monitoring sessions from the backend.
  Future<void> loadSessions(
    String examId, {
    bool loadMore = false,
    bool silent = false,
  }) async {
    if (isLoading) return;
    if (loadMore && !hasMore) return;

    isLoading = true;
    if (!silent) {
      errorMessage = null;
      _notify();
    }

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
          final index = _sessions.indexWhere((s) => s.id == session.id);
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
      if (nextCursor == 'null' || (nextCursor?.isEmpty ?? false)) {
        nextCursor = null;
      }
      errorMessage = null;
    } catch (e) {
      // Keep showing existing data if a background refresh fails.
      if (!silent || _sessions.isEmpty) {
        errorMessage = e.toString();
      }
    } finally {
      isLoading = false;
      _notify();
    }
  }

  CandidateSession _mapSession(Map<String, dynamic> data) {
    final candidate = data['candidate'];
    final candidateName =
        candidate is Map ? candidate['name']?.toString() : null;

    final rawStatus = data['status']?.toString() ?? '';
    final scoreValue = data['score'];

    return CandidateSession(
      id: data['sessionId']?.toString() ?? '',
      name: candidateName == null || candidateName.isEmpty
          ? 'Unknown candidate'
          : candidateName,
      answered: _toInt(data['answeredCount']),
      correct: scoreValue == null ? 0 : _toInt(scoreValue),
      total: _toInt(data['totalQuestions'], fallback: totalQuestions),
      remainingSeconds: _toInt(data['remainingSeconds']),
      status: _mapStatus(rawStatus),
      score: scoreValue == null ? null : _toInt(scoreValue),
      timeTakenSeconds: data['timeTakenSeconds'] == null
          ? null
          : _toInt(data['timeTakenSeconds']),
      rawStatus: rawStatus,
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

  // Load details (with per-question answers) for one candidate session.
  Future<Map<String, dynamic>?> loadSessionDetails(String sessionId) async {
    try {
      return await _apiService.getExamMonitoringSession(
        sessionId: sessionId,
      );
    } catch (e) {
      errorMessage = e.toString();
      _notify();
      return null;
    }
  }

  void updateSession(CandidateSession session) {
    final index = _sessions.indexWhere((s) => s.id == session.id);
    if (index == -1) {
      _sessions.add(session);
    } else {
      _sessions[index] = session;
    }
    _notify();
  }

  void setSessions(List<CandidateSession> sessions) {
    _sessions
      ..clear()
      ..addAll(sessions);
    _notify();
  }

  void removeSession(String sessionId) {
    _sessions.removeWhere((s) => s.id == sessionId);
    _notify();
  }

  void clearSessions() {
    _sessions.clear();
    nextCursor = null;
    errorMessage = null;
    _notify();
  }
}