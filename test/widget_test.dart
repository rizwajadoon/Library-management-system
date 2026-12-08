import 'package:flutter_test/flutter_test.dart';
import 'package:untitled/main.dart';

void main() {
  testWidgets('LibraryApp login screen smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const LibraryApp());

    // Verify that login screen is shown.
    expect(find.text('Library Book Manager'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });
}
