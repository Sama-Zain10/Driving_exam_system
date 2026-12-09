import 'package:flutter_test/flutter_test.dart';
import 'package:driving_exam_app/main.dart';

void main() {
  testWidgets('Examiner app launches', (WidgetTester tester) async {
    await tester.pumpWidget(const ExaminerAppRoot());

    expect(find.text('Examiner Dashboard'), findsOneWidget);
  });
}