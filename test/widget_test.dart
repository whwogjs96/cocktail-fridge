import 'package:cocktail_fridge/app/suljanggo_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders main tabs after splash', (WidgetTester tester) async {
    tester.binding.platformDispatcher.localeTestValue = const Locale('ko');
    tester.binding.platformDispatcher.localesTestValue = const [Locale('ko')];
    addTearDown(() {
      tester.binding.platformDispatcher.clearLocaleTestValue();
      tester.binding.platformDispatcher.clearLocalesTestValue();
    });

    await tester.pumpWidget(const ProviderScope(child: SuljanggoApp()));

    // Splash shows first; wait for the timed transition to the main shell.
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();

    expect(find.text('레시피'), findsWidgets);
    expect(find.text('좋아요'), findsOneWidget);
    expect(find.text('내 술장'), findsOneWidget);

    await tester.tap(find.text('좋아요'));
    await tester.pumpAndSettle();

    expect(find.text('만들어지길 기대하고 있어요'), findsOneWidget);
  });
}
