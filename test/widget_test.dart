import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aps_service/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: ApsApp()));
    await tester.pumpAndSettle();
    expect(find.byType(ApsApp), findsOneWidget);
  });
}
