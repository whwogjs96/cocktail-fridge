import 'package:cocktail_fridge/features/ingredients/models/user_ingredient.dart';
import 'package:cocktail_fridge/shared/utils/abv_input.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AbvInput.parse', () {
    test('reads a plain number', () {
      expect(AbvInput.parse('40'), isA<AbvValue>());
      expect((AbvInput.parse('40') as AbvValue).value, 40);
      expect((AbvInput.parse(' 47.5 ') as AbvValue).value, 47.5);
    });

    test('an empty field means clear', () {
      expect(AbvInput.parse(''), isA<AbvCleared>());
      expect(AbvInput.parse('   '), isA<AbvCleared>());
    });

    test('an unparseable field is invalid, not a clear', () {
      // These are what a slip of the finger produces in a digits-only field.
      for (final text in ['4..7', '40.5.1', '.', '..']) {
        expect(
          AbvInput.parse(text),
          isA<AbvInvalid>(),
          reason: '"$text" should not read as a deliberate clear',
        );
      }
    });
  });

  group('saving an edited liquor', () {
    const stored = UserIngredient(
      instanceId: 'a',
      ingredientId: 'gin',
      productName: '봄베이',
      abv: 47,
    );

    /// Mirrors _save() in edit_liquor_dialog.dart.
    UserIngredient save(String nameText, String abvText) {
      final name = nameText.trim();
      return switch (AbvInput.parse(abvText)) {
        AbvValue(:final value) => stored.copyWith(
          productName: name.isEmpty ? null : name,
          abv: value,
        ),
        AbvCleared() => stored.copyWith(
          productName: name.isEmpty ? null : name,
          abv: null,
        ),
        AbvInvalid() => stored.copyWith(
          productName: name.isEmpty ? null : name,
        ),
      };
    }

    test('a new number replaces the stored one', () {
      expect(save('봄베이', '40').abv, 40);
    });

    test('clearing the field clears the stored abv', () {
      expect(save('봄베이', '').abv, isNull);
    });

    test('a broken abv keeps the stored value instead of wiping it', () {
      // Renaming the bottle must not cost the user their recorded strength.
      final result = save('탱커레이', '4..7');
      expect(result.productName, '탱커레이');
      expect(result.abv, 47);
    });
  });

  group('abvInputFormatters', () {
    TextEditingValue typeInto(String oldText, String newText) {
      var value = TextEditingValue(text: newText);
      for (final formatter in abvInputFormatters) {
        value = formatter.formatEditUpdate(
          TextEditingValue(text: oldText),
          value,
        );
      }
      return value;
    }

    test('lets through digits and a single decimal point', () {
      expect(typeInto('4', '40').text, '40');
      expect(typeInto('40', '40.').text, '40.');
      expect(typeInto('40.', '40.5').text, '40.5');
    });

    test('refuses a second decimal point', () {
      expect(typeInto('40.', '40..').text, '40.');
      expect(typeInto('40.5', '40.5.').text, '40.5');
    });

    test('strips letters and symbols', () {
      expect(typeInto('4', '4a').text, '4');
      expect(typeInto('40', '40%').text, '40');
    });
  });
}
