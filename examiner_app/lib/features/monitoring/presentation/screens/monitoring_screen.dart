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
        totalQuestions: exam.questionCount,
        durationMinutes: exam.durationMinutes,
      )
        ..loadSessions(exam.id)
        ..startPolling(exam.id),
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
      appBar: const AppHeader(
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
                _buildCandidatesContent(context, provider),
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
                  '${exam.questionCount}',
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
        Icon(icon, color: teal, size: 20),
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
                'Updates automatically every 5 seconds',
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
    final bool isLoading = provider.isLoading && !provider.hasSessions;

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
            : 'Live data refreshes automatically.';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8EDF4)),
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
                      : 'Live',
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
            'In Progress',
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
            'Left / Expired',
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
        border: Border.all(color: const Color(0xFFE8EDF4)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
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

  Widget _buildCandidatesContent(
    BuildContext context,
    MonitoringProvider provider,
  ) {
    if (provider.isLoading && !provider.hasSessions) {
      return const Padding(
        padding: EdgeInsets.all(35),
        child: Center(
          child: CircularProgressIndicator(color: teal),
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
                'Candidates',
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
            child: _buildCandidateCard(context, provider, session),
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
      ],
    );
  }

  Widget _buildCandidateCard(
    BuildContext context,
    MonitoringProvider provider,
    CandidateSession session,
  ) {
    final statusColor = _statusColor(session.status);
    final isActive = session.status == CandidateStatus.inProgress;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _showSessionDetails(context, provider, session),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE8EDF4)),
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
                          'Answered ${session.answered} of ${session.total}',
                          style: const TextStyle(
                            color: Color(0xFF718096),
                            fontSize: 11,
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
              if (isActive)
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
                )
              else
                Row(
                  children: [
                    const Icon(
                      Icons.emoji_events_outlined,
                      color: Color(0xFF718096),
                      size: 17,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Score: ${session.score ?? 0} / ${session.total}',
                      style: const TextStyle(
                        color: navy,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Icon(
                      Icons.timer_outlined,
                      color: Color(0xFF718096),
                      size: 17,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Time: ${_formatDuration(session.timeTakenSeconds ?? 0)}',
                      style: const TextStyle(
                        color: Color(0xFF52657D),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 10),
              const Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    'View answers',
                    style: TextStyle(
                      color: teal,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 4),
                  Icon(
                    Icons.arrow_forward_rounded,
                    size: 15,
                    color: teal,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Bottom sheet showing every question with the candidate's answer.
  Future<void> _showSessionDetails(
    BuildContext context,
    MonitoringProvider provider,
    CandidateSession session,
  ) async {
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => _SessionDetailsSheet(
        session: session,
        loader: () => provider.loadSessionDetails(session.id),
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
        border: Border.all(color: const Color(0xFFE8EDF4)),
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
        border: Border.all(color: const Color(0xFFE8EDF4)),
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
            'No Candidates Yet',
            style: TextStyle(
              color: navy,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Candidates will appear here when they start this examination.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF718096),
              fontSize: 13,
              height: 1.6,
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
        border: Border.all(color: const Color(0xFFD8E5F3)),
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
                  'This screen refreshes automatically every 5 seconds and shows all candidate sessions for this exam. Tap a candidate to see each question and their answer.',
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
        return 'Completed';
      case CandidateStatus.disconnected:
        return 'Left / Expired';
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

// Details sheet: one row per question with the candidate's answer.
class _SessionDetailsSheet extends StatefulWidget {
  final CandidateSession session;
  final Future<Map<String, dynamic>?> Function() loader;

  const _SessionDetailsSheet({
    required this.session,
    required this.loader,
  });

  @override
  State<_SessionDetailsSheet> createState() => _SessionDetailsSheetState();
}

class _SessionDetailsSheetState extends State<_SessionDetailsSheet> {
  static const Color navy = Color(0xFF173B67);
  static const Color green = Color(0xFF21966B);
  static const Color red = Color(0xFFD94B4B);

  late Future<Map<String, dynamic>?> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.loader();
  }

  String _label(bool? value) {
    if (value == null) return 'No answer';
    return value ? 'True' : 'False';
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height * 0.85;

    return SizedBox(
      height: height,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.session.name,
                        style: const TextStyle(
                          color: navy,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.session.status ==
                                CandidateStatus.inProgress
                            ? 'In progress • answered ${widget.session.answered} of ${widget.session.total}'
                            : 'Score ${widget.session.score ?? 0} / ${widget.session.total}',
                        style: const TextStyle(
                          color: Color(0xFF718096),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: FutureBuilder<Map<String, dynamic>?>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF18A999),
                    ),
                  );
                }

                final data = snapshot.data;
                final answers = data?['answers'];

                if (data == null || answers is! List) {
                  return const Center(
                    child: Text('Could not load answers.'),
                  );
                }

                if (answers.isEmpty) {
                  return const Center(
                    child: Text('No questions found.'),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: answers.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final a = Map<String, dynamic>.from(answers[i] as Map);
                    final bool? given =
                        a['answer'] is bool ? a['answer'] as bool : null;
                    final bool? correct = a['correctAnswer'] is bool
                        ? a['correctAnswer'] as bool
                        : null;
                    final bool? isCorrect =
                        a['isCorrect'] is bool ? a['isCorrect'] as bool : null;

                    final Color color = isCorrect == null
                        ? const Color(0xFF718096)
                        : isCorrect
                            ? green
                            : red;

                    return Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(
                          color: color.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: color.withValues(alpha: 0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: Text(
                                  '${i + 1}',
                                  style: TextStyle(
                                    color: color,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  a['questionText']?.toString() ?? '',
                                  style: const TextStyle(
                                    color: navy,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                              Icon(
                                isCorrect == null
                                    ? Icons.remove_circle_outline
                                    : isCorrect
                                        ? Icons.check_circle_rounded
                                        : Icons.cancel_rounded,
                                color: color,
                                size: 20,
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Candidate answer: ${_label(given)}',
                            style: TextStyle(
                              color: color,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Correct answer: ${_label(correct)}',
                            style: const TextStyle(
                              color: Color(0xFF52657D),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}