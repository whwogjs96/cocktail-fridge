import 'package:cocktail_fridge/l10n/generated/app_localizations.dart';
import 'package:cocktail_fridge/shared/utils/photo_source_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// 술을 등록하는 순간에는 보통 술병을 손에 들고 있다. 그래서 앨범만 열지 않고
/// 촬영과 앨범 중에서 고르게 한다.
void main() {
  Future<PhotoSource?> openSheet(WidgetTester tester) async {
    PhotoSource? picked;
    var returned = false;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('ko'),
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                picked = await showPhotoSourceSheet(context);
                returned = true;
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(returned, isFalse, reason: '시트가 뜨기도 전에 닫혔다');
    return picked;
  }

  testWidgets('촬영과 앨범 선택지를 모두 보여준다', (tester) async {
    await openSheet(tester);

    expect(find.text('사진 촬영'), findsOneWidget);
    expect(find.text('앨범에서 선택'), findsOneWidget);
  });

  testWidgets('촬영을 고르면 camera 를 돌려준다', (tester) async {
    PhotoSource? picked;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('ko'),
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async =>
                  picked = await showPhotoSourceSheet(context),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('사진 촬영'));
    await tester.pumpAndSettle();

    expect(picked, PhotoSource.camera);
  });

  testWidgets('앨범을 고르면 gallery 를 돌려준다', (tester) async {
    PhotoSource? picked;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('ko'),
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async =>
                  picked = await showPhotoSourceSheet(context),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('앨범에서 선택'));
    await tester.pumpAndSettle();

    expect(picked, PhotoSource.gallery);
  });

  testWidgets('고르지 않고 닫으면 null 이다', (tester) async {
    PhotoSource? picked;
    var returned = false;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('ko'),
        home: Builder(
          builder: (context) => Scaffold(
            body: ElevatedButton(
              onPressed: () async {
                picked = await showPhotoSourceSheet(context);
                returned = true;
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // 시트 바깥을 눌러 닫는다.
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();

    expect(returned, isTrue);
    expect(picked, isNull);
  });
}
