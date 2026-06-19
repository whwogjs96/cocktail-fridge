import 'package:cocktail_fridge/app/suljanggo_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders main tabs', (WidgetTester tester) async {
    tester.binding.platformDispatcher.localeTestValue = const Locale('ko');
    tester.binding.platformDispatcher.localesTestValue = const [Locale('ko')];
    addTearDown(() {
      tester.binding.platformDispatcher.clearLocaleTestValue();
      tester.binding.platformDispatcher.clearLocalesTestValue();
    });

    await tester.pumpWidget(const SuljanggoApp());

    expect(find.text('레시피'), findsOneWidget);
    expect(find.text('좋아요'), findsOneWidget);
    expect(find.text('내 술장'), findsOneWidget);

    await tester.tap(find.text('좋아요'));
    await tester.pumpAndSettle();

    expect(find.text('찜해둔 레시피'), findsOneWidget);
  });
}
