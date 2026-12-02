import 'package:flutter_test/flutter_test.dart';
import 'package:digitly_study_planner/main.dart';

void main() {
  testWidgets('App loads smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const DigitlyStudyPlannerApp());
    expect(find.text('Digitly Study Planner'), findsOneWidget);
  });
}
