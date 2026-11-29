import 'dart:async';

import 'package:cocktail_fridge/core/submissions/submission_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('준비한 기기 정보와 API 결과를 그대로 전달한다', () async {
    final service = SubmissionService(
      readDeviceId: () async => 'device',
      readAppVersion: () async => '1.2.3',
    );
    final result = await service.send(
      failureResult: 'failed',
      submit: (metadata) async {
        expect(metadata.deviceId, 'device');
        expect(metadata.appVersion, '1.2.3');
        expect(metadata.platform, isNotEmpty);
        return 'rateLimited';
      },
    );
    expect(result, 'rateLimited');
  });

  test('기기 ID 조회 실패 시 전송하지 않고 다음 요청은 재시도한다', () async {
    var reads = 0;
    var sends = 0;
    final service = SubmissionService(
      readDeviceId: () async {
        if (reads++ == 0) throw PlatformException(code: 'storage_unavailable');
        return 'device';
      },
      readAppVersion: () async => null,
    );
    Future<String> send() => service.send(
      failureResult: 'failed',
      submit: (_) async {
        sends++;
        return 'sent';
      },
    );
    expect(await send(), 'failed');
    expect(sends, 0);
    expect(await send(), 'sent');
    expect(sends, 1);
  });

  testWidgets('기기 ID 조회가 늦게 끝나도 시간 초과 후에는 전송하지 않는다', (tester) async {
    final device = Completer<String>();
    var sends = 0;
    final service = SubmissionService(
      readDeviceId: () => device.future,
      readAppVersion: () async => null,
    );
    final result = service.send(
      failureResult: 'failed',
      submit: (_) async {
        sends++;
        return 'sent';
      },
    );
    await tester.pump(const Duration(seconds: 4));
    expect(await result, 'failed');
    device.complete('late-device');
    await tester.pump();
    expect(sends, 0);
  });

  test('선택 정보인 앱 버전 조회 실패는 전송을 막지 않는다', () async {
    final service = SubmissionService(
      readDeviceId: () async => 'device',
      readAppVersion: () async => throw PlatformException(code: 'unavailable'),
    );
    expect(
      await service.send(
        failureResult: 'failed',
        submit: (metadata) async {
          expect(metadata.appVersion, isNull);
          return 'sent';
        },
      ),
      'sent',
    );
  });

  testWidgets('앱 버전 조회가 멈춰도 버전 없이 전송한다', (tester) async {
    SubmissionMetadata? sentMetadata;
    final service = SubmissionService(
      readDeviceId: () async => 'device',
      readAppVersion: () => Completer<String?>().future,
    );
    final result = service.send(
      failureResult: 'failed',
      submit: (metadata) async {
        sentMetadata = metadata;
        return 'sent';
      },
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));
    expect(await result, 'sent');
    expect(sentMetadata, isNotNull);
    expect(sentMetadata!.appVersion, isNull);
  });

  test('전송 예외는 실패 결과로 반환한다', () async {
    final service = SubmissionService(
      readDeviceId: () async => 'device',
      readAppVersion: () async => null,
    );
    expect(
      await service.send<String>(
        failureResult: 'failed',
        submit: (_) async => throw const FormatException('invalid response'),
      ),
      'failed',
    );
  });

  test('프로그래밍 오류는 일반 전송 실패로 숨기지 않는다', () async {
    final service = SubmissionService(
      readDeviceId: () async => throw StateError('bug'),
      readAppVersion: () async => null,
    );
    await expectLater(
      service.send(failureResult: 'failed', submit: (_) async => 'sent'),
      throwsStateError,
    );
  });
}
