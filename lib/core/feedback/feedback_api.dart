import 'dart:convert';

import 'package:http/http.dart' as http;

import '../sync/api_config.dart';

/// 문의 전송 결과. 화면은 이 값에 따라 안내를 고른다.
enum FeedbackSendResult {
  /// 접수됨.
  sent,

  /// 하루에 보낼 수 있는 횟수를 넘었다.
  rateLimited,

  /// 이메일 형태가 올바르지 않다.
  invalidEmail,

  /// 네트워크 문제 등으로 보내지 못했다. 다시 시도하면 된다.
  failed,
}

/// 문의 전송 API.
class FeedbackApi {
  FeedbackApi({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final http.Client _client;
  final String _baseUrl;

  static const _timeout = Duration(seconds: 15);

  Future<FeedbackSendResult> send({
    required String message,
    required String deviceId,
    String? email,
    String? appVersion,
    String? platform,
  }) async {
    try {
      final response = await _client
          .post(
            Uri.parse('$_baseUrl/feedback'),
            headers: const {'content-type': 'application/json'},
            body: jsonEncode({
              'message': message,
              if (email != null && email.isNotEmpty) 'email': email,
              'deviceId': deviceId,
              if (appVersion != null) 'appVersion': appVersion,
              if (platform != null) 'platform': platform,
            }),
          )
          .timeout(_timeout);

      if (response.statusCode == 201) return FeedbackSendResult.sent;
      if (response.statusCode == 429) return FeedbackSendResult.rateLimited;
      if (response.statusCode == 400) {
        // 어떤 항목이 문제인지 알려줘야 사용자가 고칠 수 있다.
        if (_errorCode(response.body) == 'email_invalid') {
          return FeedbackSendResult.invalidEmail;
        }
      }
      return FeedbackSendResult.failed;
    } catch (_) {
      // 본문은 사용자가 쓴 내용이므로 로그나 예외 메시지에 싣지 않는다.
      return FeedbackSendResult.failed;
    }
  }

  String? _errorCode(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map && decoded['error'] is String) {
        return decoded['error'] as String;
      }
    } catch (_) {
      // 형식이 다르면 일반 실패로 둔다.
    }
    return null;
  }

  void close() => _client.close();
}
