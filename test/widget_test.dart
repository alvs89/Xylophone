// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:xylophone/main.dart';

void main() {
  testWidgets('renders the xylophone interface', (WidgetTester tester) async {
    await tester.pumpWidget(const XylophoneApp());

    expect(find.text('Xylophone Studio'), findsOneWidget);
    expect(find.text('Do'), findsOneWidget);
    expect(find.text('Re'), findsOneWidget);
    expect(find.text('Mi'), findsOneWidget);
    expect(find.text('Fa'), findsOneWidget);
    expect(find.text('Sol'), findsOneWidget);
    expect(find.text('La'), findsOneWidget);
    expect(find.text('Ti'), findsOneWidget);
  });
}
