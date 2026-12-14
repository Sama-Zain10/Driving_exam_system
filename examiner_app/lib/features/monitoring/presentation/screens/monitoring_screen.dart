
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/widgets/app_header.dart';
import '../../../exams/data/models/exam_model.dart';
import '../providers/monitoring_provider.dart';
import '../../data/models/candidate_session_model.dart';

class MonitoringScreen extends StatelessWidget {
  final ExamModel exam;

  const MonitoringScreen({
    super.key,
    required this.exam,
  });

  static const Color navy = Color(0xFF173B67);
  static const Color teal = Color(0xFF18A999);
  static const Color background = Color(0xFFF5F7FB);

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => MonitoringProvider(
        totalQuestions: exam.questions.length,
        durationMinutes: exam.durationMinutes,
      )..loadSessions(exam.id),
      child: _MonitoringView(exam: exam),
    );
  }
}

class _MonitoringView extends StatelessWidget {
  final ExamModel exam;

  const _MonitoringView({
    required this.exam,
  });

  static const Color navy = MonitoringScreen.navy;
  static const Color teal = MonitoringScreen.teal;
  static const Color background = MonitoringScreen.background;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppHeader(
        title: 'Live Monitoring',
      ),
      body: Consumer<MonitoringProvider>(
        builder: (context, provider, child) {
          return RefreshIndicator(
            color: teal,
            onRefresh: () => provider.loadSessions(exam.id),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 25),
              children: [
                _buildExamOverview(),

                const SizedBox(height: 22),

                _buildSectionTitle(),

                const SizedBox(height: 16),

                _buildConnectionStatus(provider),

                const SizedBox(height: 16),

                _buildStatistics(provider),

                const SizedBox(height: 16),

                _buildCandidatesContent(provider),

                const SizedBox(height: 16),

                _buildInformationCard(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildExamOverview() {
    return Container(
      width: double.infinity,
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
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Monitor',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          Text(
            exam.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              Expanded(
                child: _buildOverviewItem(
                  Icons.quiz_outlined,
                  '${exam.questions.length}',
                  'Questions',
                ),
              ),
              Expanded(
                child: _buildOverviewItem(
                  Icons.timer_outlined,
                  '${exam.durationMinutes} min',
                  'Duration',
                ),
              ),
              Expanded(
                child: _buildOverviewItem(
                  Icons.visibility_outlined,
                  exam.showFinalScore ? 'Visible' : 'Hidden',
                  'Final Score',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewItem(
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
        const SizedBox(height: 8),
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
        const SizedBox(height: 4),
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

  Widget _buildSectionTitle() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            color: teal.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(11),
          ),
          child: const Icon(
            Icons.monitor_heart_rounded,
            color: teal,
            size: 22,
          ),
        ),
        const SizedBox(width: 11),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Candidate Monitoring',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: navy,
                ),
              ),
              SizedBox(height: 3),
              Text(
                'Track examination activity',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF718096),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildConnectionStatus(MonitoringProvider provider) {
    final bool hasError = provider.errorMessage != null;
    final bool isLoading = provider.isLoading;

    final Color statusColor = hasError
        ? const Color(0xFFE05252)
        : isLoading
            ? const Color(0xFFE5A33D)
            : teal;

    final String statusTitle = hasError
        ? 'Connection Error'
        : isLoading
            ? 'Connecting to Backend'
            : 'Backend Connected';

    final String statusDescription = hasError
        ? 'Could not load candidate sessions.'
        : isLoading
            ? 'Loading examination sessions...'
            : 'Monitoring data was loaded successfully.';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE8EDF4),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              hasError
                  ? Icons.cloud_off_rounded
                  : isLoading
                      ? Icons.cloud_sync_rounded
                      : Icons.cloud_done_rounded,
              color: statusColor,
              size: 24,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  statusTitle,
                  style: const TextStyle(
                    color: navy,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  statusDescription,
                  style: const TextStyle(
                    color: Color(0xFF718096),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              hasError
                  ? 'Error'
                  : isLoading
                      ? 'Loading'
                      : 'Connected',
              style: TextStyle(
                color: statusColor,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatistics(MonitoringProvider provider) {
    return Row(
      children: [
        Expanded(
          child: _buildStatisticCard(
            'Active',
            provider.inProgressCount,
            Icons.play_circle_outline_rounded,
            teal,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatisticCard(
            'Finished',
            provider.finishedCount,
            Icons.check_circle_outline_rounded,
            const Color(0xFF3985C6),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildStatisticCard(
            'Disconnected',
            provider.disconnectedCount,
            Icons.cloud_off_rounded,
            const Color(0xFFE5A33D),
          ),
        ),
      ],
    );
  }

  Widget _buildStatisticCard(
    String title,
    int count,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: const Color(0xFFE8EDF4),
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 22,
          ),
          const SizedBox(height: 9),
          Text(
            '$count',
            style: const TextStyle(
              color: navy,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF718096),
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCandidatesContent(MonitoringProvider provider) {
    if (provider.isLoading && !provider.hasSessions) {
      return const Padding(
        padding: EdgeInsets.all(35),
        child: Center(
          child: CircularProgressIndicator(
            color: teal,
          ),
        ),
      );
    }

    if (provider.errorMessage != null && !provider.hasSessions) {
      return _buildErrorState(provider);
    }

    if (!provider.hasSessions) {
      return _buildEmptyCandidates();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Active Candidates',
                style: TextStyle(
                  color: navy,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Text(
              '${provider.sessions.length} candidates',
              style: const TextStyle(
                color: Color(0xFF718096),
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        ...provider.sessions.map(
          (session) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildCandidateCard(session),
          ),
        ),

        if (provider.hasMore)
          Center(
            child: OutlinedButton.icon(
              onPressed: provider.isLoading
                  ? null
                  : () => provider.loadSessions(
                        exam.id,
                        loadMore: true,
                      ),
              icon: const Icon(Icons.expand_more_rounded),
              label: const Text('Load More'),
            ),
          ),

        if (provider.isLoading)
          const Padding(
            padding: EdgeInsets.all(12),
            child: Center(
              child: CircularProgressIndicator(
                color: teal,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCandidateCard(CandidateSession session) {
    final statusColor = _statusColor(session.status);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE8EDF4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: teal.withValues(alpha: 0.10),
                child: const Icon(
                  Icons.person_outline_rounded,
                  color: teal,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: navy,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Session ID: ${session.id}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF718096),
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _statusLabel(session.status),
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Exam Progress',
                style: TextStyle(
                  color: Color(0xFF718096),
                  fontSize: 12,
                ),
              ),
              Text(
                '${session.answered} / ${session.total}',
                style: const TextStyle(
                  color: navy,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 9),

          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: session.progress,
              minHeight: 8,
              backgroundColor: const Color(0xFFE8EDF4),
              valueColor: const AlwaysStoppedAnimation<Color>(teal),
            ),
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              const Icon(
                Icons.timer_outlined,
                color: Color(0xFF718096),
                size: 17,
              ),
              const SizedBox(width: 6),
              Text(
                'Remaining: ${_formatDuration(session.remainingSeconds)}',
                style: const TextStyle(
                  color: Color(0xFF52657D),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(MonitoringProvider provider) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE8EDF4),
        ),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            color: Color(0xFFE05252),
            size: 42,
          ),
          const SizedBox(height: 14),
          const Text(
            'Unable to Load Candidates',
            style: TextStyle(
              color: navy,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            provider.errorMessage ?? 'Something went wrong.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF718096),
              fontSize: 12,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: provider.isLoading
                ? null
                : () => provider.loadSessions(exam.id),
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Try Again'),
            style: ElevatedButton.styleFrom(
              backgroundColor: navy,
              foregroundColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyCandidates() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 22,
        vertical: 30,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFFE8EDF4),
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: navy.withValues(alpha: 0.07),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.groups_outlined,
              color: navy,
              size: 43,
            ),
          ),
          const SizedBox(height: 17),
          const Text(
            'No Active Candidates',
            style: TextStyle(
              color: navy,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Candidate sessions will appear here when candidates start this examination.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF718096),
              fontSize: 13,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 10,
            ),
            decoration: BoxDecoration(
              color: teal.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(11),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.info_outline,
                  color: teal,
                  size: 17,
                ),
                SizedBox(width: 7),
                Text(
                  'Waiting for candidate sessions',
                  style: TextStyle(
                    color: navy,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInformationCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF1F9),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: const Color(0xFFD8E5F3),
        ),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.lightbulb_outline_rounded,
            color: navy,
            size: 22,
          ),
          SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Monitoring Information',
                  style: TextStyle(
                    color: navy,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 7),
                Text(
                  'The screen currently retrieves active sessions from the backend when opened or refreshed. Automatic real-time updates require a realtime connection. The current backend endpoint returns active sessions only.',
                  style: TextStyle(
                    color: Color(0xFF52657D),
                    fontSize: 12,
                    height: 1.6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _statusColor(CandidateStatus status) {
    switch (status) {
      case CandidateStatus.inProgress:
        return teal;
      case CandidateStatus.finished:
        return const Color(0xFF3985C6);
      case CandidateStatus.disconnected:
        return const Color(0xFFE5A33D);
    }
  }

  String _statusLabel(CandidateStatus status) {
    switch (status) {
      case CandidateStatus.inProgress:
        return 'In Progress';
      case CandidateStatus.finished:
        return 'Finished';
      case CandidateStatus.disconnected:
        return 'Disconnected';
    }
  }

  String _formatDuration(int seconds) {
    final safeSeconds = seconds < 0 ? 0 : seconds;
    final minutes = safeSeconds ~/ 60;
    final remainingSeconds = safeSeconds % 60;

    return '${minutes.toString().padLeft(2, '0')}:'
        '${remainingSeconds.toString().padLeft(2, '0')}';
  }
}
