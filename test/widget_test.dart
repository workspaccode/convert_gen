import 'package:flutter_test/flutter_test.dart';
import 'package:convert_gen/main.dart';

void main() {
  testWidgets('App startup smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const BrillanceApp());

    // Verify that the title and upload guidelines are displayed on the landing page
    expect(find.text('BRILLANCE'), findsOneWidget);
    expect(find.text('Import HTML or SVG layout file'), findsOneWidget);
  });
}
