import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/main.dart';

void main() {
  testWidgets('BIO TWIN AI renders home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const BioTwinApp());
    await tester.pumpAndSettle();
    expect(find.text('BIO TWIN AI'), findsOneWidget);
  });
}
