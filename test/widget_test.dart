// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:citypulse/main.dart';

void main() {
  testWidgets('CityPulse displays its city and title', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: CityPulseApp()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Астана'), findsOneWidget);
    expect(find.text('Куда пойдём'), findsOneWidget);
    expect(find.text('Вечер на открытой сцене'), findsOneWidget);

    await tester.tap(find.text('21'));
    await tester.pumpAndSettle();

    expect(find.text('Вечер на открытой сцене'), findsOneWidget);
    expect(find.text('Лебединое озеро'), findsNothing);

    await tester.tap(find.text('Посмотреть событие'));
    await tester.pumpAndSettle();

    expect(find.text('О событии'), findsOneWidget);
  });
}
