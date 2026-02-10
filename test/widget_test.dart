import 'package:flutter_test/flutter_test.dart';
import 'package:digital_ecommerce/main.dart';
import 'package:digital_ecommerce/user/screens/splash_screen.dart';

void main() {
  testWidgets('Splash screen rendering test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that splash screen is displayed
    expect(find.byType(SplashScreen), findsOneWidget);

    // Complete the splash screen timer to avoid "Pending timers" error
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });
}
