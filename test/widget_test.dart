import 'package:flutter_test/flutter_test.dart';
import 'package:smart_health/main.dart';

void main() {
  testWidgets('shows the measurement guide selection', (WidgetTester tester) async {
    await tester.pumpWidget(const SmartHealthApp());
    await tester.pumpAndSettle();

    expect(find.text('Choose your'), findsOneWidget);
    expect(find.text('Male guide'), findsOneWidget);
    expect(find.text('Female guide'), findsOneWidget);
  });
}