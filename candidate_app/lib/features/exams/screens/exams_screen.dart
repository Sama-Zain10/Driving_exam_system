
import 'dart:async';

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../categories/models/category_model.dart';
import '../../exam_session/screens/exam_session_screen.dart';
import '../models/exam_model.dart';
import '../providers/exams_provider.dart';

class ExamsScreen extends StatefulWidget {
  const ExamsScreen({super.key, required this.category});

  final CategoryModel category;

  @override
  State<ExamsScreen> createState() => _ExamsScreenState();
}

class _ExamsScreenState extends State<ExamsScreen> {
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ExamsProvider>().loadExams(widget.category.id);
      _startAutoRefresh();
    });
  }

  void _startAutoRefresh() {
    _refreshTimer = Timer.periodic(
      const Duration(seconds: 15),
      (_) {
        if (!mounted) return;

        if (ModalRoute.of(context)?.isCurrent == true) {
          context.read<ExamsProvider>().refreshExams(widget.category.id);
        }
      },
    );
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final provider = context.read<ExamsProvider>();

    final picked = await showDatePicker(
      context: context,
      initialDate: provider.selectedDate ?? DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      provider.setDate(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExamsProvider>();

    return Scaffold(
      appBar: AppBar(title: Text(widget.category.name)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Available Exams',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              _buildDateFilter(provider),
              const SizedBox(height: 16),
              Expanded(child: _buildContent(provider)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateFilter(ExamsProvider provider) {
    final date = provider.selectedDate;

    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: _pickDate,
            icon: const Icon(Icons.calendar_today_outlined),
            label: Text(
              date == null
                  ? 'Search by date'
                  : DateFormat('EEE, d MMM yyyy').format(date),
            ),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              foregroundColor: AppColors.primary,
            ),
          ),
        ),
        if (date != null) ...[
          const SizedBox(width: 8),
          IconButton(
            onPressed: provider.clearDate,
            icon: const Icon(Icons.close),
            tooltip: 'Clear date',
          ),
        ],
      ],
    );
  }

  Widget _buildContent(ExamsProvider provider) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              provider.error!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.error),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => provider.loadExams(widget.category.id),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (!provider.hasExams) {
      return const Center(
        child: Text(
          'No exams available yet.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    }

    final exams = provider.filteredExams;

    if (exams.isEmpty) {
      return const Center(
        child: Text(
          'No exams on this date.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => provider.refreshExams(widget.category.id),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: exams.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) => _ExamCard(
          exam: exams[index],
          categoryId: widget.category.id,
        ),
      ),
    );
  }
}

class _ExamCard extends StatelessWidget {
  const _ExamCard({
    required this.exam,
    required this.categoryId,
  });

  final ExamModel exam;
  final String categoryId;

  Color get _statusColor {
    switch (exam.status) {
      case ExamStatus.available:
        return AppColors.success;
      case ExamStatus.inProgress:
        return AppColors.secondary;
      case ExamStatus.full:
      case ExamStatus.expired:
        return AppColors.warning;
      case ExamStatus.completed:
      case ExamStatus.abandoned:
      case ExamStatus.unavailable:
        return AppColors.textSecondary;
    }
  }

  String get _statusLabel {
    switch (exam.status) {
      case ExamStatus.available:
        return 'Available';
      case ExamStatus.inProgress:
        return 'In progress';
      case ExamStatus.full:
        return 'Full';
      case ExamStatus.completed:
        return 'Completed';
      case ExamStatus.abandoned:
        return 'Left';
      case ExamStatus.expired:
        return 'Time expired';
      case ExamStatus.unavailable:
        return 'Unavailable';
    }
  }

  String get _buttonLabel {
    switch (exam.status) {
      case ExamStatus.available:
        return 'Start Exam';
      case ExamStatus.inProgress:
        return 'Continue Exam';
      case ExamStatus.full:
        return 'Exam is full, try again later';
      case ExamStatus.completed:
        return 'Already taken';
      case ExamStatus.abandoned:
        return 'You left this exam';
      case ExamStatus.expired:
        return 'Time expired';
      case ExamStatus.unavailable:
        return 'Not available';
    }
  }

  Future<void> _startExam(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ExamSessionScreen(exam: exam),
      ),
    );

    if (!context.mounted) return;

    await context.read<ExamsProvider>().refreshExams(categoryId);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    exam.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _statusColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _statusLabel,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _InfoRow(
              icon: Icons.calendar_today_outlined,
              text: DateFormat('EEE, d MMM yyyy').format(exam.examDate),
            ),
            const SizedBox(height: 6),
            _InfoRow(
              icon: Icons.timer_outlined,
              text: '${exam.durationMinutes} minutes',
            ),
            const SizedBox(height: 6),
            _InfoRow(
              icon: Icons.quiz_outlined,
              text: exam.questionCount != null
                  ? '${exam.questionCount} questions (True / False)'
                  : 'True / False questions',
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: exam.status == ExamStatus.available
                  ? () => _startExam(context)
                  : null,
              child: Text(_buttonLabel),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
