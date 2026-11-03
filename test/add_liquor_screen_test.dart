import 'package:cocktail_fridge/features/ingredients/models/ingredient.dart';
import 'package:cocktail_fridge/features/ingredients/models/user_ingredient.dart';
import 'package:cocktail_fridge/features/my_bar/screens/add_liquor_screen.dart';
import 'package:cocktail_fridge/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const ingredient = Ingredient(
  id: 'gin',
  name: '진',
  category: IngredientCategory.spirit,
  isAlcoholic: true,
);

Future<void> openPage(
  WidgetTester tester,
  void Function(UserIngredient?) onResult,
) async {
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('ko'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: TextButton(
            onPressed: () async {
              FocusScope.of(context).unfocus();
              onResult(
                await Navigator.of(context).push<UserIngredient>(
                  MaterialPageRoute(
                    builder: (_) =>
                        const AddLiquorScreen(ingredient: ingredient),
                  ),
                ),
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'page avoids keyboard without autofocus and returns entered data',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 700);
      addTearDown(tester.view.reset);
      UserIngredient? result;
      await openPage(tester, (value) => result = value);
      expect(find.byType(AddLiquorScreen), findsOneWidget);
      expect(find.byType(BottomSheet), findsNothing);
      expect(tester.testTextInput.isVisible, isFalse);
      await tester.enterText(find.byType(TextField).at(0), '내 진');
      await tester.enterText(find.byType(TextField).at(1), '40.5');
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.byType(FilledButton));
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      expect(result?.ingredientId, 'gin');
      expect(result?.productName, '내 진');
      expect(result?.abv, 40.5);
      expect(find.byType(AddLiquorScreen), findsNothing);
    },
  );

  testWidgets('back cancels without adding a product', (tester) async {
    var returned = false;
    UserIngredient? result;
    await openPage(tester, (value) {
      returned = true;
      result = value;
    });
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(returned, isTrue);
    expect(result, isNull);
  });
}
