import 'package:flutter_test/flutter_test.dart';
import 'package:kuin/main.dart';

void main() {
  testWidgets('KuinApp smoke test', (WidgetTester tester) async {
    // Build KuinApp and trigger a frame.
    await tester.pumpWidget(const KuinApp());

    // Verify app title or tagline is shown.
    expect(find.text('Kuis Seberapa UIN Kamu'), findsOneWidget);
  });
}
