import 'package:cocktail_fridge/features/ingredients/models/user_ingredient.dart';
import 'package:cocktail_fridge/features/my_bar/widgets/edit_liquor_dialog.dart';
import 'package:cocktail_fridge/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// 보유 술 수정에서 사진을 바꾸거나 지울 수 있어야 한다. 사진을 고르기만 하고
/// 취소했을 때 파일이 남지 않는 것도 함께 확인한다.
void main() {
  const stored = UserIngredient(
    instanceId: 'a',
    ingredientId: 'gin',
    productName: '봄베이',
    abv: 47,
    photoPath: '/tmp/already_saved.png',
  );

  Future<UserIngredient?> openDialog(
    WidgetTester tester,
    UserIngredient item,
  ) async {
    UserIngredient? result;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('ko'),
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                result = await showEditLiquorDialog(context, item);
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return result;
  }

  testWidgets('사진이 있으면 변경과 제거 버튼이 보인다', (tester) async {
    await openDialog(tester, stored);

    expect(find.text('사진 변경'), findsOneWidget);
    expect(find.text('사진 제거'), findsOneWidget);
  });

  testWidgets('사진이 없으면 추가 버튼만 보인다', (tester) async {
    await openDialog(tester, stored.copyWith(photoPath: null));

    expect(find.text('사진 추가'), findsOneWidget);
    expect(find.text('사진 제거'), findsNothing);
  });

  testWidgets('사진 변경 시트를 닫아도 기존 사진이 그대로 남는다', (tester) async {
    // 시트를 띄웠다가 그냥 닫는 것은 사진을 지우겠다는 뜻이 아니다.
    UserIngredient? result;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('ko'),
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                result = await showEditLiquorDialog(context, stored);
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('사진 변경'));
    await tester.pumpAndSettle();
    expect(find.text('사진 촬영'), findsOneWidget, reason: '선택 시트가 뜨지 않았다');

    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();

    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();

    expect(result!.photoPath, stored.photoPath);
  });

  testWidgets('사진을 제거하고 저장하면 photoPath 가 비워진다', (tester) async {
    UserIngredient? result;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('ko'),
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                result = await showEditLiquorDialog(context, stored);
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('사진 제거'));
    await tester.pumpAndSettle();
    // 제거하면 버튼이 사라지고 추가 버튼으로 바뀐다.
    expect(find.text('사진 추가'), findsOneWidget);

    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();

    expect(result, isNotNull);
    expect(result!.photoPath, isNull);
    // 다른 값은 건드리지 않는다.
    expect(result!.productName, '봄베이');
    expect(result!.abv, 47);
  });

  testWidgets('사진을 건드리지 않으면 기존 경로가 그대로 유지된다', (tester) async {
    UserIngredient? result;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('ko'),
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                result = await showEditLiquorDialog(context, stored);
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, '탱커레이');
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();

    expect(result!.photoPath, stored.photoPath);
    expect(result!.productName, '탱커레이');
  });
}
