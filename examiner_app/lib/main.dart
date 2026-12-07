import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'features/categories/presentation/providers/categories_provider.dart';
import 'features/categories/presentation/screens/categories_screen.dart';
import 'features/exams/presentation/providers/exams_provider.dart';
void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CategoriesProvider()),
        ChangeNotifierProvider(create: (_) => ExamsProvider()),
      ],
      child: const ExaminerApp(),
    ),
  );
}

class ExaminerApp extends StatelessWidget {
  const ExaminerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Examiner App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const CategoriesScreen(),
    );
  }
}