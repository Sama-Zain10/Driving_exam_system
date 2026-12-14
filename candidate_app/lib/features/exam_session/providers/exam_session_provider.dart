import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../../exams/models/exam_model.dart';
import '../data/exam_session_repository.dart';
import '../models/exam_finish_response.dart';
import '../models/exam_result.dart';
import '../models/question_model.dart';

class ExamSessionProvider extends ChangeNotifier {
  ExamSessionProvider({ExamSessionRepository? repository})
      : _repository = repository ?? MockExamSessionRepository();

  final ExamSessionRepository _repository;

  String? _sessionId;
  DateTime? _startedAt;
  DateTime? _deadline;
  Duration _clockOffset = Duration.zero;
  List<QuestionModel> _questions = [];
  final Map<String, bool> _answers = {};
  int _currentIndex = 0;
  Duration _remaining = Duration.zero;
  Timer? _timer;

  bool _isLoading = false;
  bool _isEnding = false;
  String? _error;
  ExamResult? _result;

  List<QuestionModel> get questions => _questions;
  int get currentIndex => _currentIndex;
  QuestionModel? get currentQuestion =>
      _questions.isEmpty ? null : _questions[_currentIndex];
  Duration get remaining => _remaining;
  bool get isLoading => _isLoading;
  bool get isEnding => _isEnding;
  String? get error => _error;
  ExamResult? get result => _result;
  int get answeredCount => _answers.length;
  int get unansweredCount => _questions.length - _answers.length;
  bool get isFirst => _currentIndex == 0;
  bool get isLast => _currentIndex == _questions.length - 1;

  bool? answerFor(String questionId) => _answers[questionId];
  bool isAnswered(int index) => _answers.containsKey(_questions[index].id);

  Future<void> start(ExamModel exam) async {
    _timer?.cancel();
    _sessionId = null;
    _questions = [];
    _answers.clear();
    _currentIndex = 0;
    _result = null;
    _error = null;
    _isEnding = false;
    _isLoading = true;
    notifyListeners();

    try {
      final data = await _repository.startExam(exam);
      _sessionId = data.sessionId;
      _questions = data.questions;
      _startedAt = DateTime.now();
      _deadline = data.deadline;
      _clockOffset = data.clockOffset;
      _updateRemaining();
      _startTicker();
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  void _startTicker() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _onTick());
  }

  void _updateRemaining() {
    final left = _deadline!.difference(DateTime.now().add(_clockOffset));
    _remaining = left.isNegative ? Duration.zero : left;
  }

  void _onTick() {
    _updateRemaining();
    if (_remaining == Duration.zero) {
      finish(timeUp: true);
    } else {
      notifyListeners();
    }
  }

  void goTo(int index) {
    if (index < 0 || index >= _questions.length) return;
    _currentIndex = index;
    notifyListeners();
  }

  void next() => goTo(_currentIndex + 1);

  void previous() => goTo(_currentIndex - 1);

  Future<void> answer(bool value) async {
    final question = currentQuestion;
    final sessionId = _sessionId;
    if (question == null || sessionId == null || _isEnding) return;

    final questionNumber = _currentIndex + 1;
    final previousAnswer = _answers[question.id];
    _answers[question.id] = value;
    _error = null;
    notifyListeners();

    try {
      await _repository.submitAnswer(
        sessionId: sessionId,
        questionId: question.id,
        answer: value,
        currentQuestion: questionNumber,
      );
    } catch (e) {
      if (previousAnswer == null) {
        _answers.remove(question.id);
      } else {
        _answers[question.id] = previousAnswer;
      }
      _error = e.toString();
      notifyListeners();

      // The server says the time is over, so close the exam.
      if (e is ApiException && e.isExpired) {
        await finish(timeUp: true);
      }
    }
  }

  Future<void> finish({bool timeUp = false}) {
    return _end(timeUp ? ExamOutcome.timeUp : ExamOutcome.finished);
  }

  Future<void> leave() => _end(ExamOutcome.left);

  Future<void> _end(ExamOutcome requested) async {
    final sessionId = _sessionId;
    if (_isEnding || _result != null || sessionId == null) return;

    _isEnding = true;
    _timer?.cancel();
    _error = null;
    notifyListeners();

    final localTimeTaken = DateTime.now().difference(_startedAt!);

    try {
      final ExamFinishResponse response = requested == ExamOutcome.left
          ? await _repository.leaveExam(sessionId)
          : await _repository.finishExam(sessionId);

      _result = ExamResult(
        outcome: response.expired ? ExamOutcome.timeUp : requested,
        score: response.score,
        totalQuestions: response.total ?? _questions.length,
        timeTaken: response.timeTakenSeconds != null
            ? Duration(seconds: response.timeTakenSeconds!)
            : localTimeTaken,
      );
    } catch (e) {
      _error = e.toString();
      _isEnding = false;
      // Keep the timer running, so a failed submission is retried.
      _startTicker();
    }

    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}