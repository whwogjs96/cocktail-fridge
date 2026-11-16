import 'dart:convert';

import 'package:cocktail_fridge/core/feedback/recipe_tip_api.dart';
import 'package:cocktail_fridge/features/my_bar/screens/recipe_tip_screen.dart';
import 'package:cocktail_fridge/features/recipes/data/recipe_repository.dart';
import 'package:cocktail_fridge/features/recipes/models/abv_range.dart';
import 'package:cocktail_fridge/features/recipes/models/recipe.dart';
import 'package:cocktail_fridge/features/recipes/models/recipe_difficulty.dart';
import 'package:cocktail_fridge/features/recipes/models/recipe_glass_type.dart';
import 'package:cocktail_fridge/features/recipes/models/recipe_ingredient.dart';
import 'package:cocktail_fridge/features/recipes/models/recipe_ingredient_role.dart';
import 'package:cocktail_fridge/features/recipes/models/recipe_method.dart';
import 'package:cocktail_fridge/features/recipes/providers/recipe_providers.dart';
import 'package:cocktail_fridge/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 훈수두기는 어떤 레시피 이야기인지 함께 보내야 한다. 고르지 않으면
/// 새 레시피 요청으로 나가야 하고, 이름은 비워도 보낼 수 있어야 한다.
Recipe _recipe(String id, String name) => Recipe(
  id: id,
  name: name,
  description: '설명',
  imageAssetPath: '',
  difficulty: RecipeDifficulty.easy,
  abv: const AbvRange(10, 12),
  baseIngredientId: 'gin',
  glassType: RecipeGlassType.rocks,
  method: RecipeMethod.build,
  ingredients: const [
    RecipeIngredient(
      ingredientId: 'gin',
      amountText: '45ml',
      role: RecipeIngredientRole.required,
    ),
  ],
  steps: const ['섞는다'],
);

class _Recipes implements RecipeRepository {
  @override
  Future<List<Recipe>> fetchRecipes() async => [
    _recipe('mojito', '모히토'),
    _recipe('gin_tonic', '진토닉'),
  ];
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  ({RecipeTipApi api, List<String> bodies}) fakeApi(int status) {
    final bodies = <String>[];
    return (
      api: RecipeTipApi(
        baseUrl: 'https://example.test',
        client: MockClient((request) async {
          bodies.add(request.body);
          return http.Response('{}', status);
        }),
      ),
      bodies: bodies,
    );
  }

  Future<void> pumpScreen(WidgetTester tester, RecipeTipApi api) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [recipeRepositoryProvider.overrideWithValue(_Recipes())],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('ko'),
          home: RecipeTipScreen(api: api),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// 전송 중에는 스피너가 돌아 pumpAndSettle 이 끝나지 않으므로 직접
  /// 시간을 흘린다. 앱 버전 조회의 2초 대기를 넘길 만큼 펌프한다.
  Future<void> tapSend(WidgetTester tester) async {
    await tester.tap(find.text('보내기'));
    for (var i = 0; i < 40; i += 1) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('레시피 목록과 새 레시피 요청이 모두 보인다', (tester) async {
    final fake = fakeApi(201);
    await pumpScreen(tester, fake.api);

    await tester.tap(find.byType(DropdownButtonFormField<String?>));
    await tester.pumpAndSettle();

    expect(find.text('새 레시피 추가 요청'), findsWidgets);
    expect(find.text('모히토'), findsWidgets);
    expect(find.text('진토닉'), findsWidgets);
  });

  testWidgets('내용을 비우고 보내면 보내지 않고 안내한다', (tester) async {
    final fake = fakeApi(201);
    await pumpScreen(tester, fake.api);

    await tapSend(tester);

    expect(find.text('훈수 내용을 적어주세요.'), findsOneWidget);
    expect(fake.bodies, isEmpty, reason: '빈 훈수가 서버로 나갔다');
  });

  testWidgets('레시피를 고르지 않으면 새 레시피 요청으로 나간다', (tester) async {
    final fake = fakeApi(201);
    await pumpScreen(tester, fake.api);

    await tester.enterText(find.byType(TextField).first, '모히토 추가해주세요');
    await tapSend(tester);

    expect(fake.bodies, hasLength(1));
    final sent = jsonDecode(fake.bodies.single) as Map<String, dynamic>;
    expect(sent.containsKey('recipeId'), isFalse);
    expect(sent.containsKey('recipeName'), isFalse);
    expect(sent['message'], '모히토 추가해주세요');
  });

  testWidgets('고른 레시피의 id 와 이름이 함께 나간다', (tester) async {
    // 앱에만 있는 레시피는 서버가 id 만으로 무엇인지 알 수 없다.
    final fake = fakeApi(201);
    await pumpScreen(tester, fake.api);

    await tester.tap(find.byType(DropdownButtonFormField<String?>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('모히토').last);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, '라임이 너무 많아요');
    await tapSend(tester);

    final sent = jsonDecode(fake.bodies.single) as Map<String, dynamic>;
    expect(sent['recipeId'], 'mojito');
    expect(sent['recipeName'], '모히토');
  });

  testWidgets('이름을 비우면 본문에 넣지 않는다', (tester) async {
    final fake = fakeApi(201);
    await pumpScreen(tester, fake.api);

    await tester.enterText(find.byType(TextField).first, '훈수');
    await tapSend(tester);

    final sent = jsonDecode(fake.bodies.single) as Map<String, dynamic>;
    expect(sent.containsKey('creditName'), isFalse);
  });

  testWidgets('이름을 적으면 함께 나간다', (tester) async {
    final fake = fakeApi(201);
    await pumpScreen(tester, fake.api);

    await tester.enterText(find.byType(TextField).first, '훈수');
    await tester.enterText(find.byType(TextField).last, '홍길동');
    await tapSend(tester);

    final sent = jsonDecode(fake.bodies.single) as Map<String, dynamic>;
    expect(sent['creditName'], '홍길동');
  });

  testWidgets('하루 한도를 넘으면 그 사실을 알려준다', (tester) async {
    final fake = fakeApi(429);
    await pumpScreen(tester, fake.api);

    await tester.enterText(find.byType(TextField).first, '훈수');
    await tapSend(tester);

    expect(find.text('오늘은 더 보낼 수 없어요. 내일 다시 시도해 주세요.'), findsOneWidget);
  });

  testWidgets('실패해도 적은 내용이 남아 있다', (tester) async {
    final fake = fakeApi(500);
    await pumpScreen(tester, fake.api);

    await tester.enterText(find.byType(TextField).first, '공들여 쓴 훈수');
    await tapSend(tester);

    expect(find.text('훈수를 보내지 못했어요. 잠시 후 다시 시도해 주세요.'), findsOneWidget);
    expect(find.text('공들여 쓴 훈수'), findsOneWidget);
  });
}
