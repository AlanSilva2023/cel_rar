import 'package:flutter_test/flutter_test.dart';
import 'package:cel_rar/main.dart';

void main() {
  testWidgets('CelRarApp smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const CelRarApp());
    expect(find.text('cel_rar'), findsOneWidget);
  });
}
