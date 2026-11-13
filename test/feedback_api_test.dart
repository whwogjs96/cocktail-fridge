import 'dart:convert';

import 'package:cocktail_fridge/core/feedback/device_id.dart';
import 'package:cocktail_fridge/core/feedback/feedback_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 문의 전송은 실패 사유마다 안내가 달라야 한다. 전부 "실패"로 뭉뚱그리면
/// 사용자는 이메일 오타를 고칠 기회를 잃는다.
void main() {
  FeedbackApi apiReturning(int status, {String body = '{}'}) {
    return FeedbackApi(
      baseUrl: 'https://example.test',
      client: MockClient((_) async => http.Response(body, status)),
    );
  }

  test('201 이면 접수된 것으로 본다', () async {
    final result = await apiReturning(201).send(
      message: '안녕',
      deviceId: 'd',
    );
    expect(result, FeedbackSendResult.sent);
  });

  test('429 면 하루 한도를 넘은 것으로 본다', () async {
    final result = await apiReturning(429).send(message: '안녕', deviceId: 'd');
    expect(result, FeedbackSendResult.rateLimited);
  });

  test('이메일 오류는 따로 알려준다', () async {
    final result = await apiReturning(
      400,
      body: '{"error":"email_invalid"}',
    ).send(message: '안녕', deviceId: 'd', email: 'broken');
    expect(result, FeedbackSendResult.invalidEmail);
  });

  test('서버 오류는 일반 실패로 본다', () async {
    final result = await apiReturning(500).send(message: '안녕', deviceId: 'd');
    expect(result, FeedbackSendResult.failed);
  });

  test('네트워크가 끊겨도 예외를 던지지 않는다', () async {
    // 화면이 멈추면 안 되므로 예외 대신 실패 결과를 돌려준다.
    final api = FeedbackApi(
      baseUrl: 'https://example.test',
      client: MockClient((_) async => throw const SocketExceptionStub()),
    );
    expect(await api.send(message: '안녕', deviceId: 'd'),
        FeedbackSendResult.failed);
  });

  test('이메일을 비우면 본문에 아예 넣지 않는다', () async {
    Map<String, dynamic>? sent;
    final api = FeedbackApi(
      baseUrl: 'https://example.test',
      client: MockClient((request) async {
        sent = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response('{}', 201);
      }),
    );

    await api.send(message: '안녕', deviceId: 'd', email: '');

    expect(sent!.containsKey('email'), isFalse);
    expect(sent!['message'], '안녕');
    expect(sent!['deviceId'], 'd');
  });

  group('기기 ID', () {
    test('한 번 만들면 계속 같은 값을 쓴다', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final first = await loadOrCreateDeviceId(preferences: prefs);
      final second = await loadOrCreateDeviceId(preferences: prefs);

      expect(first, second);
      expect(first.length, 24);
    });

    test('기기마다 다른 값이 만들어진다', () async {
      SharedPreferences.setMockInitialValues({});
      final a = await loadOrCreateDeviceId(
        preferences: await SharedPreferences.getInstance(),
      );
      SharedPreferences.setMockInitialValues({});
      final b = await loadOrCreateDeviceId(
        preferences: await SharedPreferences.getInstance(),
      );

      expect(a, isNot(b));
    });
  });
}

class SocketExceptionStub implements Exception {
  const SocketExceptionStub();
}
