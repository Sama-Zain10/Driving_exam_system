
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../monitoring/presentation/screens/monitoring_screen.dart';
import '../providers/exams_provider.dart';

class ExamDetailsScreen extends StatefulWidget {
  final String examId;

  const ExamDetailsScreen({
    super.key,
    required this.examId,
  });

  static const Color navy = Color(0xFF173B67);
  static const Color teal = Color(0xFF18A999);
  static const Color background = Color(0xFFF5F7FB);

  @override
  State<ExamDetailsScreen> createState() => _ExamDetailsScreenState();
}

class _ExamDetailsScreenState extends State<ExamDetailsScreen> {
  bool _isLoadingQuestions = true;
  bool _isSavingQuestion = false;
  String? _loadError;

  static const Color navy = ExamDetailsScreen.navy;
  static const Color teal = ExamDetailsScreen.teal;
  static const Color background = ExamDetailsScreen.background;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadQuestions();
    });
  }

  Future<void> _loadQuestions() async {
    if (!mounted) return;

    setState(() {
      _isLoadingQuestions = true;
      _loadError = null;
    });

    try {
      await context.read<ExamsProvider>().loadQuestions(widget.examId);

      if (!mounted) return;

      setState(() {
        _isLoadingQuestions = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoadingQuestions = false;
        _loadError = e.toString();
      });
    }
  }

  // Add Question
  Future<void> _showQuestionDialog(BuildContext context) async {
    if (_isSavingQuestion) return;

    final result = await showDialog<_QuestionResult>(
      context: context,
      builder: (_) => const _QuestionDialog(),
    );

    if (result == null || !mounted) return;

    setState(() {
      _isSavingQuestion = true;
    });

    try {
      await context.read<ExamsProvider>().addQuestion(
            widget.examId,
            result.text,
            result.answer,
          );

      await _loadQuestions();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Question added successfully'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not add question: $e'),
          backgroundColor: const Color(0xFFD94B4B),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSavingQuestion = false;
        });
      }
    }
  }

  // Edit Question
  Future<void> _editQuestion(
    BuildContext context,
    dynamic question,
  ) async {
    if (_isSavingQuestion) return;

    // We need the existing answer to avoid accidentally changing it.
    if (question.correctAnswer is! bool) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Cannot edit this question because its correct answer is unavailable. Refresh the questions and try again.',
          ),
          backgroundColor: Color(0xFFD94B4B),
        ),
      );
      return;
    }

    final result = await showDialog<_QuestionResult>(
      context: context,
      builder: (_) => _QuestionDialog(
        initialText: question.text,
        initialAnswer: question.correctAnswer as bool,
        isEditing: true,
      ),
    );

    if (result == null || !mounted) return;

    setState(() {
      _isSavingQuestion = true;
    });

    try {
      await context.read<ExamsProvider>().updateQuestion(
            examId: widget.examId,
            questionId: question.id,
            text: result.text,
            correctAnswer: result.answer,
          );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Question updated successfully'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not update question: $e'),
          backgroundColor: const Color(0xFFD94B4B),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSavingQuestion = false;
        });
      }
    }
  }

  // Delete Question
  Future<void> _confirmDelete(
    BuildContext context,
    String questionId,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        icon: const Icon(
          Icons.delete_outline_rounded,
          color: Color(0xFFD94B4B),
          size: 35,
        ),
        title: const Text('Delete Question'),
        content: const Text(
          'Are you sure you want to delete this question?',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFD94B4B),
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    try {
      await context.read<ExamsProvider>().removeQuestion(
            widget.examId,
            questionId,
          );

      await _loadQuestions();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Question deleted successfully'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not delete question: $e'),
          backgroundColor: const Color(0xFFD94B4B),
        ),
      );
    }
  }

  Widget _buildEmptyState(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight,
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(25),
                      decoration: BoxDecoration(
                        color: teal.withValues(alpha: 0.10),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.quiz_outlined,
                        size: 55,
                        color: teal,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'No Questions Yet',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: navy,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Start building your examination by adding your first question.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF718096),
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 22),
                    FilledButton.icon(
                      onPressed: _isSavingQuestion
                          ? null
                          : () => _showQuestionDialog(context),
                      icon: const Icon(Icons.add),
                      label: const Text('Add First Question'),
                      style: FilledButton.styleFrom(
                        backgroundColor: navy,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildQuestionCard(
    BuildContext context,
    dynamic question,
    int index,
  ) {
    final dynamic answerValue = question.correctAnswer;
    final bool? isTrue = answerValue is bool ? answerValue : null;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: const Color(0xFFE8EDF4),
        ),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: navy.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(
                      color: navy,
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Question',
                    style: TextStyle(
                      color: Color(0xFF718096),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Question options',
                  icon: const Icon(
                    Icons.more_vert_rounded,
                    color: Color(0xFF718096),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  onSelected: (value) {
                    if (value == 'edit') {
                      _editQuestion(context, question);
                    } else if (value == 'delete') {
                      _confirmDelete(context, question.id);
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(
                            Icons.edit_outlined,
                            size: 19,
                            color: Color(0xFF173B67),
                          ),
                          SizedBox(width: 10),
                          Text('Edit Question'),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_outline,
                            size: 19,
                            color: Color(0xFFD94B4B),
                          ),
                          SizedBox(width: 10),
                          Text('Delete Question'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 13),
            Text(
              question.text,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: navy,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: isTrue == null
                    ? const Color(0xFFF1F4F8)
                    : isTrue
                        ? const Color(0xFFEAF7F1)
                        : const Color(0xFFFFF0F0),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isTrue == null
                        ? Icons.info_outline
                        : isTrue
                            ? Icons.check_circle_rounded
                            : Icons.cancel_rounded,
                    size: 18,
                    color: isTrue == null
                        ? const Color(0xFF718096)
                        : isTrue
                            ? const Color(0xFF21966B)
                            : const Color(0xFFD94B4B),
                  ),
                  const SizedBox(width: 7),
                  Text(
                    isTrue == null
                        ? 'Answer key unavailable'
                        : 'Correct Answer: ${isTrue ? "True" : "False"}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isTrue == null
                          ? const Color(0xFF718096)
                          : isTrue
                              ? const Color(0xFF21966B)
                              : const Color(0xFFD94B4B),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(
    IconData icon,
    String value,
    String label,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: teal,
          size: 20,
        ),
        const SizedBox(height: 7),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.75),
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExamsProvider>();
    final exam = provider.byId(widget.examId);

    if (exam == null) {
      return Scaffold(
        backgroundColor: background,
        appBar: AppBar(
          title: const Text('Exam Details'),
        ),
        body: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline,
                size: 55,
                color: Color(0xFFD94B4B),
              ),
              SizedBox(height: 12),
              Text(
                'Exam not found',
                style: TextStyle(
                  color: navy,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final questions = exam.questions;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text('Exam Details'),
        actions: [
          IconButton(
            tooltip: 'Refresh Questions',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _isLoadingQuestions ? null : _loadQuestions,
          ),
          IconButton(
            tooltip: 'Live Monitoring',
            icon: const Icon(Icons.monitor_heart_rounded),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MonitoringScreen(exam: exam),
                ),
              );
            },
          ),
          const SizedBox(width: 6),
        ],
      ),
      floatingActionButton: questions.isEmpty || _isLoadingQuestions
          ? null
          : FloatingActionButton.extended(
              onPressed: _isSavingQuestion
                  ? null
                  : () => _showQuestionDialog(context),
              backgroundColor: navy,
              foregroundColor: Colors.white,
              icon: _isSavingQuestion
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.add),
              label: const Text('Add Question'),
            ),
      body: Column(
        children: [
          // Exam summary
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 16, 16, 20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF173B67),
                  Color(0xFF285887),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(11),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.assignment_rounded,
                        color: Colors.white,
                        size: 25,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Examination Overview',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: teal,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Exam',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 17),
                Text(
                  exam.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _buildStat(
                        Icons.quiz_outlined,
                        '${questions.length}',
                        'Questions',
                      ),
                    ),
                    Expanded(
                      child: _buildStat(
                        Icons.timer_outlined,
                        '${exam.durationMinutes} min',
                        'Duration',
                      ),
                    ),
                    Expanded(
                      child: _buildStat(
                        Icons.visibility_outlined,
                        exam.showFinalScore ? 'Visible' : 'Hidden',
                        'Final Score',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Questions heading
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Exam Questions',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: navy,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Manage your True / False questions',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF718096),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: teal.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${questions.length} Total',
                    style: const TextStyle(
                      color: teal,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 15),

          // Questions list
          Expanded(
            child: _isLoadingQuestions
                ? const Center(
                    child: CircularProgressIndicator(
                      color: navy,
                    ),
                  )
                : _loadError != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.cloud_off_outlined,
                                size: 48,
                                color: Color(0xFFD94B4B),
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Could not load questions',
                                style: TextStyle(
                                  color: navy,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _loadError!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Color(0xFF718096),
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 16),
                              FilledButton.icon(
                                onPressed: _loadQuestions,
                                icon: const Icon(Icons.refresh),
                                label: const Text('Try Again'),
                                style: FilledButton.styleFrom(
                                  backgroundColor: navy,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : questions.isEmpty
                        ? _buildEmptyState(context)
                        : RefreshIndicator(
                            onRefresh: _loadQuestions,
                            color: navy,
                            child: ListView.builder(
                              physics:
                                  const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                0,
                                16,
                                90,
                              ),
                              itemCount: questions.length,
                              itemBuilder: (context, index) {
                                final question = questions[index];

                                return _buildQuestionCard(
                                  context,
                                  question,
                                  index,
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}

// Question result
class _QuestionResult {
  final String text;
  final bool answer;

  const _QuestionResult({
    required this.text,
    required this.answer,
  });
}

// Add / Edit Question Dialog
class _QuestionDialog extends StatefulWidget {
  final String initialText;
  final bool initialAnswer;
  final bool isEditing;

  const _QuestionDialog({
    this.initialText = '',
    this.initialAnswer = true,
    this.isEditing = false,
  });

  @override
  State<_QuestionDialog> createState() => _QuestionDialogState();
}

class _QuestionDialogState extends State<_QuestionDialog> {
  late final TextEditingController _controller;

  bool _answer = true;
  bool _showError = false;

  static const Color navy = Color(0xFF173B67);
  static const Color teal = Color(0xFF18A999);

  @override
  void initState() {
    super.initState();

    _controller = TextEditingController(
      text: widget.initialText,
    );

    _answer = widget.initialAnswer;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final text = _controller.text.trim();

    if (text.isEmpty) {
      setState(() => _showError = true);
      return;
    }

    Navigator.pop(
      context,
      _QuestionResult(
        text: text,
        answer: _answer,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.isEditing;

    return AlertDialog(
      scrollable: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      titlePadding: const EdgeInsets.fromLTRB(22, 22, 22, 8),
      contentPadding: const EdgeInsets.fromLTRB(22, 12, 22, 8),
      actionsPadding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: teal.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              isEditing ? Icons.edit_outlined : Icons.add_circle_outline,
              color: teal,
              size: 23,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              isEditing ? 'Edit Question' : 'Add Question',
              style: const TextStyle(
                color: navy,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Question Text',
              style: TextStyle(
                color: navy,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 9),
            TextField(
              controller: _controller,
              maxLines: 4,
              minLines: 2,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: 'Enter your question here...',
                errorText:
                    _showError ? 'Please enter question text' : null,
                alignLabelWithHint: true,
                filled: true,
                fillColor: const Color(0xFFF8FAFC),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              onChanged: (_) {
                if (_showError) {
                  setState(() => _showError = false);
                }
              },
            ),
            const SizedBox(height: 22),
            const Text(
              'Correct Answer',
              style: TextStyle(
                color: navy,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment<bool>(
                    value: true,
                    label: Text('True'),
                    icon: Icon(Icons.check_circle_outline),
                  ),
                  ButtonSegment<bool>(
                    value: false,
                    label: Text('False'),
                    icon: Icon(Icons.cancel_outlined),
                  ),
                ],
                selected: {_answer},
                onSelectionChanged: (selection) {
                  setState(() => _answer = selection.first);
                },
                style: SegmentedButton.styleFrom(
                  selectedBackgroundColor: teal.withValues(alpha: 0.14),
                  selectedForegroundColor: navy,
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            'Cancel',
            style: TextStyle(
              color: Color(0xFF718096),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        FilledButton.icon(
          onPressed: _save,
          icon: const Icon(Icons.save_rounded, size: 18),
          label: Text(
            isEditing ? 'Save Changes' : 'Save Question',
          ),
          style: FilledButton.styleFrom(
            backgroundColor: navy,
            foregroundColor: Colors.white,
          ),
        ),
      ],
    );
  }
}
