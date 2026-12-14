
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/section_title.dart';
import '../../../categories/presentation/providers/categories_provider.dart';
import '../../../exams/presentation/providers/exams_provider.dart';

class ExaminerDashboardScreen extends StatefulWidget {
  final ValueChanged<int> onNavigate;

  const ExaminerDashboardScreen({
    super.key,
    required this.onNavigate,
  });

  @override
  State<ExaminerDashboardScreen> createState() =>
      _ExaminerDashboardScreenState();
}

class _ExaminerDashboardScreenState extends State<ExaminerDashboardScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      try {
        await context.read<ExamsProvider>().loadExams();
      } catch (_) {}
    });
  }

  @override
  Widget build(BuildContext context) {
    final onNavigate = widget.onNavigate;

    final categoryCount =
        context.watch<CategoriesProvider>().categories.length;

    final examCount =
        context.watch<ExamsProvider>().exams.length;

    return Scaffold(
      appBar: const AppHeader(
        title: 'Examiner Dashboard',
        showBackButton: false,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 700;

          return ListView(
            padding: EdgeInsets.symmetric(
              horizontal: isWide ? 28 : 18,
              vertical: 22,
            ),
            children: [
              // Welcome section
              _WelcomeCard(
                onManageCategories: () => onNavigate(1),
                onMonitoring: () => onNavigate(2),
              ),

              const SizedBox(height: 30),

              // Overview title
              const SectionTitle(
                title: 'Overview',
                subtitle: 'Your examiner workspace at a glance',
              ),

              const SizedBox(height: 16),

              // Statistics
              if (isWide)
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        label: 'Total Categories',
                        value: '$categoryCount',
                        description: 'License categories',
                        icon: Icons.category_rounded,
                        color: const Color(0xFF4776C7),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _StatCard(
                        label: 'Total Exams',
                        value: '$examCount',
                        description: 'Created examinations',
                        icon: Icons.assignment_rounded,
                        color: const Color(0xFF18A999),
                      ),
                    ),
                  ],
                )
              else
                Column(
                  children: [
                    _StatCard(
                      label: 'Total Categories',
                      value: '$categoryCount',
                      description: 'License categories',
                      icon: Icons.category_rounded,
                      color: const Color(0xFF4776C7),
                    ),
                    const SizedBox(height: 12),
                    _StatCard(
                      label: 'Total Exams',
                      value: '$examCount',
                      description: 'Created examinations',
                      icon: Icons.assignment_rounded,
                      color: const Color(0xFF18A999),
                    ),
                  ],
                ),

              const SizedBox(height: 30),

              // Quick actions
              const SectionTitle(
                title: 'Quick Actions',
                subtitle: 'Manage your examination workspace',
              ),

              const SizedBox(height: 16),

              if (isWide)
                Row(
                  children: [
                    Expanded(
                      child: _ActionCard(
                        icon: Icons.category_rounded,
                        title: 'Manage Categories',
                        subtitle:
                            'Add and organize driving license categories.',
                        color: const Color(0xFF4776C7),
                        onTap: () => onNavigate(1),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _ActionCard(
                        icon: Icons.monitor_heart_rounded,
                        title: 'Live Monitoring',
                        subtitle:
                            'View candidate sessions and exam progress.',
                        color: const Color(0xFF18A999),
                        onTap: () => onNavigate(2),
                      ),
                    ),
                  ],
                )
              else
                Column(
                  children: [
                    _ActionCard(
                      icon: Icons.category_rounded,
                      title: 'Manage Categories',
                      subtitle:
                          'Add and organize driving license categories.',
                      color: const Color(0xFF4776C7),
                      onTap: () => onNavigate(1),
                    ),
                    const SizedBox(height: 12),
                    _ActionCard(
                      icon: Icons.monitor_heart_rounded,
                      title: 'Live Monitoring',
                      subtitle:
                          'View candidate sessions and exam progress.',
                      color: const Color(0xFF18A999),
                      onTap: () => onNavigate(2),
                    ),
                  ],
                ),

              const SizedBox(height: 24),

              // Information banner
              _InfoBanner(
                icon: Icons.info_outline_rounded,
                title: 'Development Notice',
                message:
                    'Data is currently stored in memory. Persistent storage and real-time monitoring across devices will be available after backend integration.',
              ),

              const SizedBox(height: 20),
            ],
          );
        },
      ),
    );
  }
}

// Welcome card
class _WelcomeCard extends StatelessWidget {
  final VoidCallback onManageCategories;
  final VoidCallback onMonitoring;

  const _WelcomeCard({
    required this.onManageCategories,
    required this.onMonitoring,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF173B67),
            Color(0xFF28598D),
            Color(0xFF3476A6),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF173B67).withValues(alpha: 0.18),
            blurRadius: 22,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -25,
            top: -35,
            child: Icon(
              Icons.directions_car_rounded,
              size: 150,
              color: Colors.white.withValues(alpha: 0.07),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.drive_eta_rounded,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                'Welcome, Examiner!',
                style: TextStyle(
                  fontSize: 15,
                  color: Color(0xFFD8E8F8),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 7),
              const Text(
                'Driving Theory\nExamination System',
                style: TextStyle(
                  fontSize: 25,
                  height: 1.25,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Create exams, manage license categories, and follow candidate sessions from one place.',
                style: TextStyle(
                  fontSize: 13,
                  height: 1.6,
                  color: Color(0xFFE0EAF4),
                ),
              ),
              const SizedBox(height: 22),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  FilledButton.icon(
                    onPressed: onManageCategories,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF18A999),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(0, 44),
                    ),
                    icon: const Icon(
                      Icons.category_outlined,
                      size: 18,
                    ),
                    label: const Text('Categories'),
                  ),
                  OutlinedButton.icon(
                    onPressed: onMonitoring,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(
                        color: Colors.white70,
                      ),
                      minimumSize: const Size(0, 44),
                    ),
                    icon: const Icon(
                      Icons.monitor_heart_outlined,
                      size: 18,
                    ),
                    label: const Text('Monitoring'),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Statistics card
class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String description;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.description,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(19),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: const Color(0xFFE9EEF5),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF173B67).withValues(alpha: 0.035),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.11),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              icon,
              color: color,
              size: 27,
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF718096),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF173B67),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF98A4B5),
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.trending_up_rounded,
            color: color.withValues(alpha: 0.7),
            size: 22,
          ),
        ],
      ),
    );
  }
}

// Quick action card
class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFFE9EEF5),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.11),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 25,
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF173B67),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.4,
                        color: Color(0xFF718096),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: color,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Information banner
class _InfoBanner extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;

  const _InfoBanner({
    required this.icon,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF2FA),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFD8E6F4),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: Color(0xFF4776C7),
            size: 23,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF173B67),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  message,
                  style: const TextStyle(
                    color: Color(0xFF526A83),
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
