import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../exams/models/exam_model.dart';
import '../../exams/providers/exams_provider.dart';
import '../providers/exam_session_provider.dart';
import 'result_screen.dart';
import '../models/exam_result.dart';

class ExamSessionScreen extends StatefulWidget {
  const ExamSessionScreen({super.key, required this.exam});

  final ExamModel exam;

  @override
  State<ExamSessionScreen> createState() => _ExamSessionScreenState();
}

class _ExamSessionScreenState extends State<ExamSessionScreen> {
  bool _started = false;
  bool _openedResult = false;

  bool _handledAlreadyAttempted = false;
  bool _handledFull = false;

  void _handleExamFull() {
    if (_handledFull) return;
    _handledFull = true;

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      navigator.pop();
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'This exam is full right now. Pull down to refresh and try again.',
          ),
          backgroundColor: AppColors.warning,
        ),
      );
    });
  }

  void _handleAlreadyAttempted() {
    if (_handledAlreadyAttempted) return;
    _handledAlreadyAttempted = true;

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final examsProvider = context.read<ExamsProvider>();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      examsProvider.markAsTaken(widget.exam.id);
      navigator.pop();
      messenger.showSnackBar(
        const SnackBar(
          content: Text('You have already taken this exam.'),
          backgroundColor: AppColors.warning,
        ),
      );
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ExamSessionProvider>().start(widget.exam);
      setState(() => _started = true);
    });
  }

  String _savedStatus(ExamOutcome outcome) {
    switch (outcome) {
      case ExamOutcome.finished:
        return 'completed';
      case ExamOutcome.timeUp:
        return 'expired';
      case ExamOutcome.left:
        return 'abandoned';
    }
  }

  void _openResultIfReady(ExamSessionProvider provider) {
    final result = provider.result;
    if (result == null || _openedResult) return;
    _openedResult = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final examsProvider = context.read<ExamsProvider>();
      examsProvider.markAsTaken(widget.exam.id);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(exam: widget.exam, result: result),
        ),
      );
    });
  }

  Future<void> _confirmLeave() async {
    final provider = context.read<ExamSessionProvider>();

    final leave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Leave the exam?'),
        content: const Text(
          'If you leave now your final score will be 0 and you cannot retake this exam.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Stay'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Leave',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );

    if (leave == true) await provider.leave();
  }

  Future<void> _confirmFinish() async {
    final provider = context.read<ExamSessionProvider>();
    final unanswered = provider.unansweredCount;

    final finish = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Finish the exam?'),
        content: Text(
          unanswered == 0
              ? 'Are you sure you want to submit your answers?'
              : 'You still have $unanswered unanswered question(s). Submit anyway?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep solving'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Submit'),
          ),
        ],
      ),
    );

    if (finish == true) await provider.finish();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExamSessionProvider>();

    if (!_started || provider.isLoading) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.exam.title)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (provider.questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.exam.title)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  provider.error ?? 'Could not load the exam.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.error),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Back'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final error = provider.error?.toLowerCase() ?? '';
    if (error.contains('already attempted')) {
      _handleAlreadyAttempted();
    } else if (error.contains('exam is full')) {
      _handleExamFull();
    }

    _openResultIfReady(provider);

    final question = provider.currentQuestion!;
    final answer = provider.answerFor(question.id);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmLeave();
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: IconButton(
            icon: const Icon(Icons.close),
            tooltip: 'Leave exam',
            onPressed: provider.isEnding ? null : _confirmLeave,
          ),
          title: Text(widget.exam.title),
          actions: [_TimerChip(remaining: provider.remaining)],
        ),
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Question ${provider.currentIndex + 1} of ${provider.questions.length}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value:
                            provider.answeredCount / provider.questions.length,
                        minHeight: 8,
                        backgroundColor: Colors.white,
                        color: AppColors.secondary,
                      ),
                    ),
                  ],
                ),
              ),
              _QuestionNavigator(provider: provider),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 32,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          question.text,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            height: 1.4,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 32),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _AnswerButton(
                            label: 'TRUE',
                            color: AppColors.success,
                            isSelected: answer == true,
                            isDimmed: answer == false,
                            onTap: provider.isEnding
                                ? null
                                : () => provider.answer(true),
                          ),
                          _AnswerButton(
                            label: 'FALSE',
                            color: AppColors.error,
                            isSelected: answer == false,
                            isDimmed: answer == true,
                            onTap: provider.isEnding
                                ? null
                                : () => provider.answer(false),
                          ),
                        ],
                      ),
                      if (provider.error != null) ...[
                        const SizedBox(height: 16),
                        Text(
                          provider.error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.error),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              _buildBottomBar(provider),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomBar(ExamSessionProvider provider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: provider.isFirst || provider.isEnding
                      ? null
                      : provider.previous,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: const Text('Previous'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: provider.isLast || provider.isEnding
                      ? null
                      : provider.next,
                  child: const Text('Next'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: provider.isEnding ? null : _confirmFinish,
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.success),
            child: provider.isEnding
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    'Finish Exam (${provider.answeredCount}/${provider.questions.length} answered)',
                  ),
          ),
        ],
      ),
    );
  }
}

class _TimerChip extends StatelessWidget {
  const _TimerChip({required this.remaining});

  final Duration remaining;

  @override
  Widget build(BuildContext context) {
    final minutes = remaining.inMinutes.toString().padLeft(2, '0');
    final seconds = remaining.inSeconds
        .remainder(60)
        .toString()
        .padLeft(2, '0');
    final isUrgent = remaining.inSeconds <= 60;

    return Container(
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isUrgent ? AppColors.error : Colors.white24,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.timer_outlined, size: 18, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            '$minutes:$seconds',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestionNavigator extends StatelessWidget {
  const _QuestionNavigator({required this.provider});

  final ExamSessionProvider provider;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemCount: provider.questions.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final isCurrent = index == provider.currentIndex;
          final isAnswered = provider.isAnswered(index);

          var background = AppColors.surface;
          var foreground = AppColors.textSecondary;
          var border = AppColors.textSecondary.withValues(alpha: 0.4);

          if (isAnswered) {
            background = AppColors.secondary;
            foreground = Colors.white;
            border = AppColors.secondary;
          }
          if (isCurrent) {
            background = AppColors.primary;
            foreground = Colors.white;
            border = AppColors.primary;
          }

          return GestureDetector(
            onTap: () => provider.goTo(index),
            child: Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: background,
                shape: BoxShape.circle,
                border: Border.all(color: border),
              ),
              child: Text(
                '${index + 1}',
                style: TextStyle(
                  color: foreground,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AnswerButton extends StatelessWidget {
  const _AnswerButton({
    required this.label,
    required this.color,
    required this.isSelected,
    required this.isDimmed,
    required this.onTap,
  });

  final String label;
  final Color color;
  final bool isSelected;
  final bool isDimmed;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: isDimmed ? 0.4 : 1,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 120,
          height: 120,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(
              color: isSelected ? AppColors.textPrimary : Colors.transparent,
              width: 4,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.35),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
