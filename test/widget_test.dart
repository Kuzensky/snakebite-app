import 'package:flutter_test/flutter_test.dart';

import 'package:snakebite_sos/main.dart';

void main() {
  testWidgets('shows SOS home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const SnakebiteApp());

    expect(find.text('Snakebite SOS'), findsOneWidget);
    expect(find.text('SOS'), findsOneWidget);
  });
}
