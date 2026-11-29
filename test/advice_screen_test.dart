import 'package:cocktail_fridge/core/submissions/submission_service.dart';
import 'package:flutter/services.dart';
import 'dart:convert';

import 'package:cocktail_fridge/core/advice/advice_api.dart';
import 'package:cocktail_fridge/features/my_bar/screens/advice_screen.dart';
import 'package:cocktail_fridge/features/recipes/data/seed_recipes.dart';
import 'package:cocktail_fridge/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  ({AdviceApi api, List<Map<String, dynamic>> bodies}) fakeApi(int status) {
    final bodies = <Map<String, dynamic>>[];
    return (
      api: AdviceApi(
        baseUrl: 'https://example.test',
        client: MockClient((request) async {
          bodies.add(jsonDecode(request.body) as Map<String, dynamic>);
          return http.Response('{}', status);
        }),
      ),
      bodies: bodies,
    );
  }

  Future<void> pumpScreen(
    WidgetTester tester,
    AdviceApi api, {
    SubmissionService? submissionService,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('ko'),
          home: AdviceScreen(
            api: api,
            submissionService: submissionService,
            recipes: seedRecipes.take(3).toList(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> selectTarget(WidgetTester tester, String label) async {
    await tester.tap(find.text('레시피를 선택해 주세요'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
  }

  Future<void> tapSend(WidgetTester tester) async {
    final button = find.text('훈수 보내기');
    await tester.scrollUntilVisible(
      button,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(button);
    for (var i = 0; i < 40; i += 1) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> acceptPrivacy(WidgetTester tester) async {
    for (final key in const [
      Key('privacy-collection-consent'),
      Key('privacy-overseas-consent'),
    ]) {
      final tile = tester.widget<CheckboxListTile>(find.byKey(key));
      tile.onChanged!(true);
      await tester.pump();
    }
  }

  testWidgets('선택 목록의 첫 항목은 레시피 추가 요청이다', (tester) async {
    final fake = fakeApi(201);
    await pumpScreen(tester, fake.api);

    await tester.tap(find.text('레시피를 선택해 주세요'));
    await tester.pumpAndSettle();

    final firstTile = tester.widget<ListTile>(find.byType(ListTile).first);
    expect((firstTile.title! as Text).data, '레시피 추가 요청');
  });

  testWidgets('레시피를 선택하기 전에는 작성란과 전송 버튼을 숨긴다', (tester) async {
    final fake = fakeApi(201);
    await pumpScreen(tester, fake.api);

    expect(find.text('훈수 보내기'), findsNothing);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('기존 레시피 훈수에 레시피 ID와 이름을 함께 보낸다', (tester) async {
    final fake = fakeApi(201);
    await pumpScreen(tester, fake.api);

    await selectTarget(tester, '위스키 하이볼');
    await tester.enterText(find.byType(TextField).first, '토닉워터 양을 확인해 주세요');
    await acceptPrivacy(tester);
    await tapSend(tester);

    expect(fake.bodies, hasLength(1));
    expect(fake.bodies.single['kind'], 'recipe');
    expect(fake.bodies.single['recipeId'], 'whiskey_highball');
    expect(fake.bodies.single['recipeName'], '위스키 하이볼');
  });

  testWidgets('레시피 추가 요청은 별도 종류로 보낸다', (tester) async {
    final fake = fakeApi(201);
    await pumpScreen(tester, fake.api);

    await selectTarget(tester, '레시피 추가 요청');
    await tester.enterText(find.byType(TextField).first, '비즈 니즈를 추가해 주세요');
    await acceptPrivacy(tester);
    await tapSend(tester);

    expect(fake.bodies.single['kind'], 'recipe_request');
    expect(fake.bodies.single.containsKey('recipeId'), isFalse);
    expect(fake.bodies.single['recipeName'], '레시피 추가 요청');
  });

  testWidgets('전송 실패 뒤에도 선택과 작성 내용이 남아 있다', (tester) async {
    final fake = fakeApi(500);
    await pumpScreen(tester, fake.api);

    await selectTarget(tester, '위스키 하이볼');
    await tester.enterText(find.byType(TextField).first, '공들여 쓴 훈수');
    await acceptPrivacy(tester);
    await tapSend(tester);

    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('위스키 하이볼'),
      -300,
      scrollable: scrollable,
    );
    expect(find.text('위스키 하이볼'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('공들여 쓴 훈수'),
      200,
      scrollable: scrollable,
    );
    expect(find.text('공들여 쓴 훈수'), findsOneWidget);
    expect(find.text('훈수를 보내지 못했어요. 잠시 후 다시 시도해 주세요.'), findsOneWidget);
  });

  testWidgets('필수 동의를 하지 않으면 훈수를 보내지 않는다', (tester) async {
    final fake = fakeApi(201);
    await pumpScreen(tester, fake.api);

    await selectTarget(tester, '위스키 하이볼');
    await tester.enterText(find.byType(TextField).first, '내용을 확인해 주세요');
    await tapSend(tester);

    expect(find.text('전송하려면 개인정보 수집·이용과 국외 이전에 모두 동의해 주세요.'), findsOneWidget);
    expect(fake.bodies, isEmpty);
  });

  testWidgets('기기 ID 조회 실패 후 내용을 유지하고 다시 보낼 수 있다', (tester) async {
    final fake = fakeApi(500);
    var reads = 0;
    await pumpScreen(
      tester,
      fake.api,
      submissionService: SubmissionService(
        readDeviceId: () async {
          if (reads++ == 0) {
            throw PlatformException(code: 'storage_unavailable');
          }
          return 'device';
        },
        readAppVersion: () async => '1.0',
      ),
    );
    await selectTarget(tester, '위스키 하이볼');
    await tester.enterText(find.byType(TextField).first, '작성한 내용');
    await acceptPrivacy(tester);
    await tapSend(tester);
    expect(fake.bodies, isEmpty);
    expect(tester.takeException(), isNull);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNotNull);
    final fields = tester.widgetList<TextField>(find.byType(TextField));
    expect(fields.first.controller!.text, '작성한 내용');
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tapSend(tester);
    expect(fake.bodies, hasLength(1));
  });
}
