import 'package:cocktail_fridge/core/submissions/submission_service.dart';
import 'package:flutter/services.dart';
import 'package:cocktail_fridge/core/feedback/feedback_api.dart';
import 'package:cocktail_fridge/features/my_bar/screens/contact_screen.dart';
import 'package:cocktail_fridge/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 문의 화면은 로그인 없이 쓰므로 이메일을 비워도 보낼 수 있어야 하고,
/// 실패했을 때는 왜 실패했는지 알려줘야 한다.
void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  /// 지정한 상태 코드를 돌려주는 가짜 서버. 보낸 본문을 기록한다.
  ({FeedbackApi api, List<String> bodies}) fakeApi(
    int status, {
    String body = '{}',
  }) {
    final bodies = <String>[];
    return (
      api: FeedbackApi(
        baseUrl: 'https://example.test',
        client: MockClient((request) async {
          bodies.add(request.body);
          return http.Response(body, status);
        }),
      ),
      bodies: bodies,
    );
  }

  Future<void> pumpScreen(
    WidgetTester tester,
    FeedbackApi api, {
    SubmissionService? submissionService,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('ko'),
        home: ContactScreen(api: api, submissionService: submissionService),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// 보내기를 누르고 전송이 끝날 때까지 기다린다.
  ///
  /// 전송 중에는 버튼이 로딩 스피너로 바뀌는데, 스피너는 멈추지 않는
  /// 애니메이션이라 pumpAndSettle 이 영원히 끝나지 않는다. 그래서 정해진
  /// 횟수만큼 펌프한다.
  Future<void> tapSend(WidgetTester tester) async {
    final button = find.text('보내기');
    await tester.scrollUntilVisible(
      button,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(button);
    // 전송 중에는 버튼이 로딩 스피너로 바뀐다. 스피너는 멈추지 않는
    // 애니메이션이라 pumpAndSettle 이 끝나지 않으므로 직접 시간을 흘린다.
    // 앱 버전 조회의 3초 대기를 넘길 만큼 충분히 펌프한다.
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

  testWidgets('내용을 비우고 보내면 보내지 않고 안내한다', (tester) async {
    final fake = fakeApi(201);
    await pumpScreen(tester, fake.api);

    await tapSend(tester);

    expect(find.text('문의 내용을 적어주세요.'), findsOneWidget);
    expect(fake.bodies, isEmpty, reason: '빈 문의가 서버로 나갔다');
  });

  testWidgets('이메일 없이도 보낼 수 있다', (tester) async {
    final fake = fakeApi(201);
    await pumpScreen(tester, fake.api);

    await tester.enterText(find.byType(TextField).first, '레시피 더 늘려주세요');
    await acceptPrivacy(tester);
    await tapSend(tester);

    expect(fake.bodies, hasLength(1));
    expect(fake.bodies.single, contains('레시피 더 늘려주세요'));
    expect(fake.bodies.single, isNot(contains('"email"')));
  });

  testWidgets('하루 한도를 넘으면 그 사실을 알려준다', (tester) async {
    final fake = fakeApi(429);
    await pumpScreen(tester, fake.api);

    await tester.enterText(find.byType(TextField).first, '안녕');
    await acceptPrivacy(tester);
    await tapSend(tester);

    expect(find.text('오늘은 더 보낼 수 없어요. 내일 다시 시도해 주세요.'), findsOneWidget);
  });

  testWidgets('이메일이 잘못되면 그 항목을 짚어준다', (tester) async {
    final fake = fakeApi(400, body: '{"error":"email_invalid"}');
    await pumpScreen(tester, fake.api);

    await tester.enterText(find.byType(TextField).first, '안녕');
    await tester.enterText(find.byType(TextField).last, 'broken');
    await acceptPrivacy(tester);
    await tapSend(tester);

    expect(find.text('이메일 주소를 다시 확인해 주세요.'), findsOneWidget);
  });

  testWidgets('실패해도 적은 내용이 남아 있다', (tester) async {
    // 다시 쓰게 만들면 사용자는 문의를 포기한다.
    final fake = fakeApi(500);
    await pumpScreen(tester, fake.api);

    await tester.enterText(find.byType(TextField).first, '공들여 쓴 문의');
    await acceptPrivacy(tester);
    await tapSend(tester);

    expect(find.text('문의를 보내지 못했어요. 잠시 후 다시 시도해 주세요.'), findsOneWidget);
    expect(find.text('공들여 쓴 문의'), findsOneWidget);
  });

  testWidgets('기기 정보와 플랫폼이 함께 전달된다', (tester) async {
    final fake = fakeApi(201);
    await pumpScreen(tester, fake.api);

    await tester.enterText(find.byType(TextField).first, '안녕');
    await acceptPrivacy(tester);
    await tapSend(tester);

    expect(fake.bodies.single, contains('"deviceId"'));
    expect(fake.bodies.single, contains('"platform"'));
  });

  testWidgets('필수 동의를 하지 않으면 문의를 보내지 않는다', (tester) async {
    final fake = fakeApi(201);
    await pumpScreen(tester, fake.api);

    await tester.enterText(find.byType(TextField).first, '안녕');
    final tile = tester.widget<CheckboxListTile>(
      find.byKey(const Key('privacy-collection-consent')),
    );
    tile.onChanged!(true);
    await tester.pump();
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
