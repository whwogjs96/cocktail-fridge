import 'package:cocktail_fridge/features/ingredients/models/ingredient.dart';
import 'package:cocktail_fridge/features/my_bar/widgets/add_liquor_sheet.dart';
import 'package:cocktail_fridge/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('liquor sheet keeps its content inside the bottom safe area', (
    tester,
  ) async {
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
  });
}
