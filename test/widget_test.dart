import 'package:flutter_test/flutter_test.dart';
import 'package:kototinder/main.dart';

void main() {
  testWidgets('Kototinder app starts', (WidgetTester tester) async {
    await tester.pumpWidget(const KototinderApp());

    expect(find.text('Kototinder'), findsOneWidget);
    expect(find.text('Найди своего любимца'), findsOneWidget);
  });
}
