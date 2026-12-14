import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/section_title.dart';
import '../../../exams/data/models/exam_model.dart';
import '../../../exams/presentation/providers/exams_provider.dart';
import 'monitoring_screen.dart';

class MonitoringOverviewScreen extends StatefulWidget {
  const MonitoringOverviewScreen({super.key});

  @override
  State<MonitoringOverviewScreen> createState() =>
      _MonitoringOverviewScreenState();
}

class _MonitoringOverviewScreenState
    extends State<MonitoringOverviewScreen> {
  static const Color primary = Color(0xFF173B67);
  static const Color secondary = Color(0xFF18A999);
  static const Color background = Color(0xFFF5F7FB);

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      _reload(context.read<ExamsProvider>());
    });
  }

  // loadExams rethrows; the error is already shown from errorMessage.
  Future<void> _reload(ExamsProvider provider) async {
    try {
      await provider.loadExams();
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: const AppHeader(
        title: 'Live Monitoring',
        showBackButton: false,
      ),
      body: Consumer<ExamsProvider>(
        builder: (context, provider, child) {
          final exams = provider.exams;

          if (provider.isLoading && exams.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(
                color: secondary,
              ),
            );
          }

          if (provider.errorMessage != null && exams.isEmpty) {
            return _buildErrorState(
              context,
              provider.errorMessage!,
            );
          }

          if (exams.isEmpty) {
            return _buildEmptyState(context);
          }

          return RefreshIndicator(
            color: secondary,
            onRefresh: () => _reload(provider),
            child: _buildExamsList(context, exams, provider),
          );
        },
      ),
    );
  }

  Widget _buildExamsList(
    BuildContext context,
    List<ExamModel> exams,
    ExamsProvider provider,
  ) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [primary, Color(0xFF285B8F)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Exam Monitoring',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Select an exam to view its monitoring dashboard.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.monitor_heart_outlined,
                  color: Colors.white,
                  size: 34,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 28),

        SectionTitle(
          title: 'Choose an exam',
          subtitle: '${exams.length} exams available for monitoring',
        ),

        const SizedBox(height: 16),

        for (final exam in exams)
          _buildExamCard(context, exam),

        if (provider.isLoading)
          const Padding(
            padding: EdgeInsets.all(12),
            child: Center(
              child: CircularProgressIndicator(
                color: secondary,
              ),
            ),
          ),

        if (provider.errorMessage != null)
          _buildInlineError(provider.errorMessage!),

        const SizedBox(height: 12),

        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFEAF1F9),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: const Color(0xFFD8E5F3),
            ),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline,
                color: primary,
                size: 20,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Select an examination to view its active candidate sessions. Pull down to refresh the examination list.',
                  style: TextStyle(
                    color: Color(0xFF52657D),
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildExamCard(
    BuildContext context,
    ExamModel exam,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: primary.withValues(alpha: 0.06),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MonitoringScreen(exam: exam),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: secondary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(
                    Icons.assignment_outlined,
                    color: secondary,
                    size: 27,
                  ),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        exam.title,
                        style: const TextStyle(
                          color: primary,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 12,
                        runSpacing: 6,
                        children: [
                          _buildInfo(
                            Icons.quiz_outlined,
                            '${exam.questionCount} questions',
                          ),
                          _buildInfo(
                            Icons.schedule,
                            '${exam.durationMinutes} min',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: secondary,
                  size: 17,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfo(
    IconData icon,
    String text,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 14,
          color: Colors.grey.shade600,
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: secondary.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.monitor_heart_outlined,
                size: 54,
                color: secondary,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'No exams to monitor yet',
              style: TextStyle(
                color: primary,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Create an exam first. It will appear here for monitoring.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(
    BuildContext context,
    String message,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              color: Color(0xFFE05252),
              size: 48,
            ),
            const SizedBox(height: 16),
            const Text(
              'Unable to Load Exams',
              style: TextStyle(
                color: primary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF718096),
                fontSize: 12,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                _reload(context.read<ExamsProvider>());
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInlineError(String message) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF0F0),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline,
            color: Color(0xFFE05252),
            size: 19,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: Color(0xFFB83232),
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}