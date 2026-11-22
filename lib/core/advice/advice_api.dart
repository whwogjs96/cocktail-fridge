import 'dart:convert';

import 'package:http/http.dart' as http;

import '../sync/api_config.dart';

enum AdviceSendResult { sent, rateLimited, invalidEmail, failed }

/// 레시피에 대한 수정 의견과 추가 요청을 별도 API로 보낸다.
class AdviceApi {
  AdviceApi({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final http.Client _client;
  final String _baseUrl;

  static const _timeout = Duration(seconds: 15);

  Future<AdviceSendResult> send({
    required bool isRecipeRequest,
    required String recipeName,
    required String message,
    required String deviceId,
    String? recipeId,
    String? email,
    String? appVersion,
    String? platform,
  }) async {
    try {
      final response = await _client
          .post(
            Uri.parse('$_baseUrl/advice'),
            headers: const {'content-type': 'application/json'},
            body: jsonEncode({
              'kind': isRecipeRequest ? 'recipe_request' : 'recipe',
              if (recipeId != null) 'recipeId': recipeId,
              'recipeName': recipeName,
              'message': message,
              if (email != null && email.isNotEmpty) 'email': email,
              'deviceId': deviceId,
              if (appVersion != null) 'appVersion': appVersion,
              if (platform != null) 'platform': platform,
            }),
          )
          .timeout(_timeout);

      if (response.statusCode == 201) return AdviceSendResult.sent;
      if (response.statusCode == 429) return AdviceSendResult.rateLimited;
      if (response.statusCode == 400 &&
          _errorCode(response.body) == 'email_invalid') {
        return AdviceSendResult.invalidEmail;
      }
      return AdviceSendResult.failed;
    } catch (_) {
      // 사용자가 쓴 본문은 로그나 예외 메시지에 싣지 않는다.
      return AdviceSendResult.failed;
    }
  }

  String? _errorCode(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map && decoded['error'] is String) {
        return decoded['error'] as String;
      }
    } catch (_) {
      // 형식이 다르면 일반 실패로 처리한다.
    }
    return null;
  }

  void close() => _client.close();
}
