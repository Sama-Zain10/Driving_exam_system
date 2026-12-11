
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'features/exams/providers/exams_provider.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/auth_provider.dart';
import 'features/auth/login_screen.dart';
import 'features/categories/providers/categories_provider.dart';
import 'features/exam_session/providers/exam_session_provider.dart';
void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CategoriesProvider()),
        ChangeNotifierProvider(create: (_) => ExamsProvider()),
                ChangeNotifierProvider(create: (_) => ExamSessionProvider()),
      ],
      child: const CandidateApp(),
    ),
  );
}

class CandidateApp extends StatelessWidget {
  const CandidateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Candidate App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const LoginScreen(),
    );
  }
}