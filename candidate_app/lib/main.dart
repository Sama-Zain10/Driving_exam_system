import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/auth_gate.dart';
import 'features/auth/auth_provider.dart';
import 'features/categories/data/api_categories_repository.dart';
import 'features/categories/providers/categories_provider.dart';
import 'features/exam_session/data/api_exam_session_repository.dart';
import 'features/exam_session/providers/exam_session_provider.dart';
import 'features/exams/data/api_exams_repository.dart';
import 'features/exams/providers/exams_provider.dart';



Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  debugPrint('STEP 1: Flutter initialized');

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  debugPrint('STEP 2: Firebase initialized');

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(
          create: (_) =>
              CategoriesProvider(repository: ApiCategoriesRepository()),
        ),
        ChangeNotifierProvider(
          create: (_) => ExamsProvider(repository: ApiExamsRepository()),
        ),
        ChangeNotifierProvider(
          create: (_) =>
              ExamSessionProvider(repository: ApiExamSessionRepository()),
        ),
      ],
      child: const CandidateApp(),
    ),
  );

  debugPrint('STEP 3: runApp called');
}
class CandidateApp extends StatelessWidget {
  const CandidateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Candidate App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const AuthGate(),
    );
  }
}
