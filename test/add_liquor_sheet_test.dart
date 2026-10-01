import 'package:cocktail_fridge/features/ingredients/models/ingredient.dart';
import 'package:cocktail_fridge/features/my_bar/widgets/add_liquor_sheet.dart';
import 'package:cocktail_fridge/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('liquor sheet handles safe area and keyboard inset', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);

    const ingredient = Ingredient(
      id: 'old_tom_gin',
      name: '올드 톰 진',
      category: IngredientCategory.spirit,
      isAlcoholic: true,
    );

    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ko'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showAddLiquorSheet(context, ingredient),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    final sheet = find.byType(BottomSheet);
    expect(sheet, findsOneWidget);
    expect(
      find.descendant(of: sheet, matching: find.byType(SafeArea)),
      findsOneWidget,
    );

    final animatedPadding = find.descendant(
      of: sheet,
      matching: find.byType(AnimatedPadding),
    );
    expect(animatedPadding, findsOneWidget);
    expect(
      find.descendant(of: sheet, matching: find.byType(SingleChildScrollView)),
      findsOneWidget,
    );

    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetViewInsets);
    await tester.pump();

    expect(
      tester.widget<AnimatedPadding>(animatedPadding).padding,
      const EdgeInsets.only(bottom: 300),
    );
  });
}
