import 'package:flutter_test/flutter_test.dart';

import 'package:sample_test/main.dart';

void main() {
  testWidgets('FocusFlow app renders home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const FocusFlowApp());

    expect(find.text('FocusFlow'), findsWidgets);
    expect(find.text('Focus'), findsWidgets);
    expect(find.text('Tasks'), findsWidgets);
    expect(find.text('Insights'), findsOneWidget);
  });
}
