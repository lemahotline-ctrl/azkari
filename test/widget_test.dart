
import 'package:flutter_test/flutter_test.dart';
import 'package:azkari/main.dart';

void main() {
  testWidgets('home shows morning and evening cards', (tester) async {
    await tester.pumpWidget(const AzkarApp());
    await tester.pumpAndSettle();
    expect(find.text('أذكار الصباح'), findsWidgets);
    expect(find.text('أذكار المساء'), findsWidgets);
  });
}
