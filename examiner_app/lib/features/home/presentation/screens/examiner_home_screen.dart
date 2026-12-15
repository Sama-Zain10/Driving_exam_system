import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../categories/presentation/screens/categories_screen.dart';
import '../../../monitoring/presentation/screens/monitoring_overview_screen.dart';
import '../../../notifications/presentation/providers/notifications_provider.dart';
import '../../../notifications/presentation/screens/notifications_screen.dart';
import 'examiner_dashboard_screen.dart';

class ExaminerHomeScreen extends StatefulWidget {
  const ExaminerHomeScreen({super.key});

  @override
  State<ExaminerHomeScreen> createState() => _ExaminerHomeScreenState();
}

class _ExaminerHomeScreenState extends State<ExaminerHomeScreen> {
  static const Color primary = Color(0xFF173B67);
  static const Color secondary = Color(0xFF18A999);

  int _selectedIndex = 0;
  NotificationsProvider? _notifications;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      _notifications = context.read<NotificationsProvider>();

      _notifications!.onNewNotification = (n) {
        if (!mounted) return;

        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              duration: const Duration(seconds: 6),
              behavior: SnackBarBehavior.floating,
              backgroundColor: primary,
              content: Text('${n.title}: ${n.message}'),
              action: SnackBarAction(
                label: 'VIEW',
                textColor: secondary,
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const NotificationsScreen(),
                    ),
                  );
                },
              ),
            ),
          );
      };
    });
  }

  @override
  void dispose() {
    _notifications?.onNewNotification = null;
    super.dispose();
  }

  void _navigateToTab(int index) {
    if (index < 0 || index > 2) return;

    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      ExaminerDashboardScreen(onNavigate: _navigateToTab),
      const CategoriesScreen(),
      const MonitoringOverviewScreen(),
    ];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _selectedIndex,
          children: pages,
        ),
      ),
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          height: 72,
          backgroundColor: Colors.white,
          indicatorColor: secondary.withValues(alpha: 0.13),
          elevation: 8,
          labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>(
            (states) {
              final selected = states.contains(WidgetState.selected);

              return TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                color: selected ? primary : Colors.grey.shade600,
              );
            },
          ),
          iconTheme: WidgetStateProperty.resolveWith<IconThemeData>(
            (states) {
              final selected = states.contains(WidgetState.selected);

              return IconThemeData(
                size: 23,
                color: selected ? secondary : Colors.grey.shade500,
              );
            },
          ),
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: _navigateToTab,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.category_outlined),
              selectedIcon: Icon(Icons.category_rounded),
              label: 'Categories',
            ),
            NavigationDestination(
              icon: Icon(Icons.monitor_heart_outlined),
              selectedIcon: Icon(Icons.monitor_heart_rounded),
              label: 'Monitoring',
            ),
          ],
        ),
      ),
    );
  }
}