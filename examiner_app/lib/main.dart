
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'features/categories/presentation/providers/categories_provider.dart';
import 'features/exams/presentation/providers/exams_provider.dart';
import 'features/home/presentation/screens/examiner_home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ExaminerAppRoot());
}

class ExaminerAppRoot extends StatelessWidget {
  const ExaminerAppRoot({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => CategoriesProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => ExamsProvider(),
        ),
      ],
      child: MaterialApp(
        title: 'Driving Theory - Examiner',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const ExaminerHomeScreen(),
      ),
    );
  }
}
