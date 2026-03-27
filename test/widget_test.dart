import 'package:flutter_test/flutter_test.dart';
import 'package:go_along_app/main.dart';

void main() {
  testWidgets('App launches without errors', (WidgetTester tester) async {
    await tester.pumpWidget(const GoAlongApp());
    expect(find.text('Go Along'), findsOneWidget);
  });
}
