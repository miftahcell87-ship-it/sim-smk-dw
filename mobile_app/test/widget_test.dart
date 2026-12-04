import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mobile_app/main.dart';

void main() {
  testWidgets('SIM-SMK App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: SimSmkApp(),
      ),
    );

    expect(find.byType(SimSmkApp), findsOneWidget);
  });
}
