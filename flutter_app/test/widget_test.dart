import 'package:flutter_test/flutter_test.dart';
import 'package:pixhub/main.dart';

void main() {
  testWidgets('PiXHubApp boots cleanly', (WidgetTester tester) async {
    await tester.pumpWidget(const PiXHubApp());
    expect(find.text('PiXHub'), findsOneWidget);
  });
}
