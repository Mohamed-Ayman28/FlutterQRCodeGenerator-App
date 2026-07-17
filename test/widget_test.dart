import 'package:flutter_test/flutter_test.dart';

import 'package:code_generator_app/main.dart';

void main() {
  testWidgets('renders qr generator screen', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('QR Studio'), findsOneWidget);
    expect(find.text('Save QR Code'), findsOneWidget);
    expect(find.text('Share QR Code'), findsOneWidget);
  });
}
