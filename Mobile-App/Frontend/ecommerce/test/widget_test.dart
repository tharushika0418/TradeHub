// Basic widget test for the TradeHub app
import 'package:flutter_test/flutter_test.dart';
import 'package:ecommerce/main.dart';

void main() {
  testWidgets('TradeHub app smoke test', (WidgetTester tester) async {
    // Build the TradeHub app and trigger a frame
    await tester.pumpWidget(const TradeHubApp());
    await tester.pump();

    // Verify the app renders the TradeHub title
    expect(find.text('TradeHub'), findsWidgets);
  });
}
