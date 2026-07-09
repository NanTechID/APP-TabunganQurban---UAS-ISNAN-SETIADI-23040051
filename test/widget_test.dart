import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:qurban_app/main.dart';
import 'package:qurban_app/providers/qurban_provider.dart';

void main() {
  testWidgets('Smoke test QurbanApp boot', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => QurbanProvider(),
        child: const QurbanApp(),
      ),
    );

    // Verify that our Al-Falah Qurban title starts on login screen
    expect(find.text('Al-Falah Qurban'), findsOneWidget);
  });
}
