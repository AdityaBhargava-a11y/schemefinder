import 'package:flutter_test/flutter_test.dart';
import 'package:schemefinder/main.dart';

void main() {
  testWidgets('SchemeFinderApp renders home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const SchemeFinderApp());
    await tester.pumpAndSettle();
    expect(find.text('SchemeFinder'), findsOneWidget);
  });
}