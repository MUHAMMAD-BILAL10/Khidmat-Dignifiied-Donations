// Widget tests for the Khidmat app

import 'package:flutter_test/flutter_test.dart';
import 'package:khidmat/main.dart';

void main() {
  testWidgets('Khidmat app loads successfully', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const KhidmatApp());

    // Verify that the app title is displayed
    expect(find.text('Khidmat'), findsOneWidget);

    // Verify the tagline is displayed
    expect(find.text('Dignified Donations'), findsOneWidget);
  });

  testWidgets('Request Aid button navigates to create request screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const KhidmatApp());

    // Find and tap the Request Aid card
    expect(find.text('Request Aid'), findsOneWidget);

    await tester.tap(find.text('Request Aid'));
    await tester.pumpAndSettle();

    // Verify navigation to Create Request screen
    expect(find.text('Create Request'), findsOneWidget);
  });
}
