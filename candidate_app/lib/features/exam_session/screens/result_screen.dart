import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../exams/models/exam_model.dart';
import '../models/exam_result.dart';

import 'package:provider/provider.dart';

import '../../exams/providers/exams_provider.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key, required this.exam, required this.result});

  final ExamModel exam;
  final ExamResult result;

  String get _title {
    switch (result.outcome) {
      case ExamOutcome.finished:
        return 'Exam Submitted';
      case ExamOutcome.timeUp:
        return "Time's Up";
      case ExamOutcome.left:
        return 'You Left the Exam';
    }
  }

  String get _message {
    switch (result.outcome) {
      case ExamOutcome.finished:
        return 'Your answers have been submitted successfully.';
      case ExamOutcome.timeUp:
        return 'The exam ended automatically. Your solved questions were scored.';
      case ExamOutcome.left:
        return 'You left before finishing, so your final score is 0.';
    }
  }

  IconData get _icon {
    switch (result.outcome) {
      case ExamOutcome.finished:
        return Icons.check_circle_outline;
      case ExamOutcome.timeUp:
        return Icons.timer_off_outlined;
      case ExamOutcome.left:
        return Icons.exit_to_app;
    }
  }

  Color get _color {
    switch (result.outcome) {
      case ExamOutcome.finished:
        return AppColors.success;
      case ExamOutcome.timeUp:
        return AppColors.warning;
      case ExamOutcome.left:
        return AppColors.error;
    }
  }

  String get _timeTaken {
    final minutes = result.timeTaken.inMinutes;
    final seconds = result.timeTaken.inSeconds.remainder(60);
    return '${minutes}m ${seconds}s';
  }

  @override
  Widget build(BuildContext context) {
    final score = result.score;

    return Scaffold(
      appBar: AppBar(title: Text(exam.title), automaticallyImplyLeading: false),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(_icon, size: 88, color: _color),
                const SizedBox(height: 16),
                Text(
                  _title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 24),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: score != null
                        ? Column(
                            children: [
                              const Text(
                                'Your final score',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '$score / ${result.totalQuestions}',
                                style: const TextStyle(
                                  fontSize: 48,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          )
                        : const Column(
                            children: [
                              Icon(
                                Icons.lock_outline,
                                size: 32,
                                color: AppColors.textSecondary,
                              ),
                              SizedBox(height: 8),
                              Text(
                                'The examiner chose not to show the final score for this exam.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.timer_outlined,
                      size: 18,
                      color: AppColors.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Time taken: $_timeTaken',
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () {
                    context.read<ExamsProvider>().markAsTaken(exam.id);
                    Navigator.pop(context);
                  },
                  child: const Text('Back to Exams'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
