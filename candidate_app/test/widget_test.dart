
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:candidate_app/main.dart';
import 'package:candidate_app/features/auth/auth_provider.dart';

void main() {
  testWidgets('Candidate App launches successfully',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
        ],
        child: const CandidateApp(),
      ),
    );

    expect(find.text('Welcome Back'), findsOneWidget);
  });
}
