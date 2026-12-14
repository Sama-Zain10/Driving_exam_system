
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../categories/data/models/category_model.dart';
import '../../data/models/exam_model.dart';
import '../providers/exams_provider.dart';
import 'create_exam_screen.dart';
import 'edit_exam_screen.dart';
import 'exam_details_screen.dart';

class ExamsListScreen extends StatefulWidget {
  final CategoryModel category;

  const ExamsListScreen({
    super.key,
    required this.category,
  });

  @override
  State<ExamsListScreen> createState() => _ExamsListScreenState();
}

class _ExamsListScreenState extends State<ExamsListScreen> {
  static const Color navy = Color(0xFF173B67);
  static const Color teal = Color(0xFF18A999);
  static const Color red = Color(0xFFD94B4B);

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadExams();
      }
    });
  }

  Future<void> _loadExams() async {
    try {
      await context.read<ExamsProvider>().loadExams();
    } catch (e) {
      // The provider stores the loading error.
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    String examId,
    String examTitle,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(
          Icons.delete_outline_rounded,
          color: red,
          size: 34,
        ),
        title: const Text('Delete Exam?'),
        content: Text(
          'Are you sure you want to delete "$examTitle"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true || !context.mounted) return;

    try {
      await context.read<ExamsProvider>().removeExam(examId);

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Exam deleted successfully'),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not delete exam: $e'),
        ),
      );
    }
  }

  Future<void> _openCreateExam(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CreateExamScreen(
          categoryId: widget.category.id,
        ),
      ),
    );

    if (mounted) {
      await _loadExams();
    }
  }

  void _openExamDetails(BuildContext context, String examId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ExamDetailsScreen(
          examId: examId,
        ),
      ),
    );
  }

  Future<void> _openEditExam(
    BuildContext context,
    ExamModel exam,
  ) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditExamScreen(
          exam: exam,
        ),
      ),
    );

    if (mounted) {
      await _loadExams();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExamsProvider>();
    final exams = provider.examsOf(widget.category.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category.name),
        actions: [
          IconButton(
            tooltip: 'Refresh exams',
            onPressed: provider.isLoading ? null : _loadExams,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      floatingActionButton: exams.isEmpty || provider.isLoading
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _openCreateExam(context),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Create Exam'),
            ),
      body: _buildBody(provider, exams),
    );
  }

  Widget _buildBody(
    ExamsProvider provider,
    List<ExamModel> exams,
  ) {
    if (provider.isLoading && exams.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(
          color: teal,
        ),
      );
    }

    if (provider.errorMessage != null && exams.isEmpty) {
      return _LoadError(
        message: provider.errorMessage!,
        onRetry: _loadExams,
      );
    }

    if (exams.isEmpty) {
      return _EmptyExams(
        onCreate: () => _openCreateExam(context),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadExams,
      color: teal,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF173B67),
                          Color(0xFF245C85),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(13),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: const Icon(
                            Icons.assignment_outlined,
                            color: Colors.white,
                            size: 30,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Examination Center',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                widget.category.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Manage Exams',
                              style: TextStyle(
                                fontSize: 21,
                                fontWeight: FontWeight.bold,
                                color: navy,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              'Create and organize your examinations.',
                              style: TextStyle(
                                color: Color(0xFF718096),
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE4F5F2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${exams.length} ${exams.length == 1 ? 'Exam' : 'Exams'}',
                          style: const TextStyle(
                            color: Color(0xFF168C7F),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),
                ],
              ),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final exam = exams[index];

                  return _ExamCard(
                    title: exam.title,
                    date: DateFormat.yMMMd().format(exam.date),
                    duration: exam.durationMinutes,
                    questionCount: exam.questionCount,
                    onTap: () => _openExamDetails(
                      context,
                      exam.id,
                    ),
                    onEdit: () => _openEditExam(
                      context,
                      exam,
                    ),
                    onDelete: () => _confirmDelete(
                      context,
                      exam.id,
                      exam.title,
                    ),
                  );
                },
                childCount: exams.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExamCard extends StatelessWidget {
  final String title;
  final String date;
  final int duration;
  final int questionCount;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ExamCard({
    required this.title,
    required this.date,
    required this.duration,
    required this.questionCount,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF0F8),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.assignment_outlined,
                      color: Color(0xFF173B67),
                      size: 25,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 3),
                      child: Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF173B67),
                        ),
                      ),
                    ),
                  ),
                  PopupMenuButton<String>(
                    tooltip: 'Exam options',
                    icon: const Icon(
                      Icons.more_vert,
                      color: Color(0xFF718096),
                    ),
                    onSelected: (value) {
                      if (value == 'edit') onEdit();
                      if (value == 'delete') onDelete();
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(
                              Icons.edit_outlined,
                              size: 19,
                              color: Color(0xFF173B67),
                            ),
                            SizedBox(width: 10),
                            Text('Edit Exam'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(
                              Icons.delete_outline,
                              size: 19,
                              color: Color(0xFFD94B4B),
                            ),
                            SizedBox(width: 10),
                            Text('Delete Exam'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 18),
              const Divider(height: 1),
              const SizedBox(height: 14),

              Wrap(
                spacing: 18,
                runSpacing: 12,
                children: [
                  _ExamInfo(
                    icon: Icons.calendar_today_outlined,
                    text: date,
                  ),
                  _ExamInfo(
                    icon: Icons.timer_outlined,
                    text: '$duration min',
                  ),
                  _ExamInfo(
                    icon: Icons.quiz_outlined,
                    text: '$questionCount questions',
                  ),
                ],
              ),

              const SizedBox(height: 14),

              const Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    'View exam details',
                    style: TextStyle(
                      color: Color(0xFF18A999),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 5),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 15,
                    color: Color(0xFF18A999),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExamInfo extends StatelessWidget {
  final IconData icon;
  final String text;

  const _ExamInfo({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 16,
          color: const Color(0xFF18A999),
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF718096),
          ),
        ),
      ],
    );
  }
}

class _EmptyExams extends StatelessWidget {
  final VoidCallback onCreate;

  const _EmptyExams({
    required this.onCreate,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF0F8),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Icon(
                Icons.assignment_outlined,
                size: 58,
                color: Color(0xFF173B67),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'No Exams Yet',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
                color: Color(0xFF173B67),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Create your first exam for this license category.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF718096),
                height: 1.5,
              ),
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Create First Exam'),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _LoadError({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 55,
              color: Color(0xFFD94B4B),
            ),
            const SizedBox(height: 16),
            const Text(
              'Could Not Load Exams',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: Color(0xFF173B67),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF718096),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
