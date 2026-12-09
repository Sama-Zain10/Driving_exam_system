
import 'package:flutter/foundation.dart';
import '../../data/models/candidate_session_model.dart';

class MonitoringProvider extends ChangeNotifier {
  final int totalQuestions;
  final int durationMinutes;

  final List<CandidateSession> _sessions = [];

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

  // Add or update a candidate session received from the data source.
  void updateSession(CandidateSession session) {
    final index = _sessions.indexWhere((s) => s.id == session.id);

    if (index == -1) {
      _sessions.add(session);
    } else {
      _sessions[index] = session;
    }

    notifyListeners();
  }

  // Replace all sessions with the latest data from the data source.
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
    notifyListeners();
  }
}
