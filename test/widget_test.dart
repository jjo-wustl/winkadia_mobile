// test/widget_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:winkadia_mobile/app/vision3_app.dart';

void main() {
  testWidgets('Vision3 app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const Vision3App());
    await tester.pumpAndSettle();

    expect(find.text('DISCOVER'), findsOneWidget);
  });
}