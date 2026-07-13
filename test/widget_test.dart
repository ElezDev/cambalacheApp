import 'package:flutter_test/flutter_test.dart';

import 'package:cambalachate_app/main.dart';

void main() {
  testWidgets('App renders splash screen', (WidgetTester tester) async {
    await tester.pumpWidget(const CambalachateApp());
    expect(find.text('Cambaláchate'), findsOneWidget);
  });
}
