import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:azkari/main.dart';

Future<void> _capture(WidgetTester tester, Widget widget, String name) async {
  tester.view.physicalSize = const Size(1320, 2868);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(widget);
  await tester.pumpAndSettle();
  await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$name.png'));
}

void main() {
  testWidgets('screenshots', (tester) async {
    await _capture(tester, const AzkarApp(), 'home');
  });
}
