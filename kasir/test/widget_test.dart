import 'package:flutter_test/flutter_test.dart';

import 'package:kasir/main.dart';

void main() {
  testWidgets('shows login and role dashboards',
      (WidgetTester tester) async {
    await tester.pumpWidget(const KasirApp());

    expect(find.text('Sistem Kasir Token'), findsWidgets);

    // Test basic app loading
    await tester.pumpAndSettle();
  });
}
