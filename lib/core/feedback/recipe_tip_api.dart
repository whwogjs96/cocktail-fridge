import 'dart:convert';

import 'package:http/http.dart' as http;

import '../sync/api_config.dart';
import 'feedback_api.dart';

/// 레시피 훈수 전송 API.
///
/// 결과 종류는 문의와 같으므로 [FeedbackSendResult] 를 함께 쓴다. 다만
/// 이메일을 받지 않으므로 invalidEmail 은 나오지 않는다.
class RecipeTipApi {
  RecipeTipApi({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final http.Client _client;
  final String _baseUrl;

  static const _timeout = Duration(seconds: 15);

  /// [recipeId] 와 [recipeName] 이 비어 있으면 새 레시피 요청으로 본다.
  Future<FeedbackSendResult> send({
    required String message,
    required String deviceId,
    String? recipeId,
    String? recipeName,
    String? creditName,
    String? appVersion,
    String? platform,
  }) async {
    try {
      final response = await _client
          .post(
            Uri.parse('$_baseUrl/recipe-tips'),
            headers: const {'content-type': 'application/json'},
            body: jsonEncode({
              'message': message,
              'deviceId': deviceId,
              if (recipeId != null && recipeId.isNotEmpty) 'recipeId': recipeId,
              if (recipeName != null && recipeName.isNotEmpty)
                'recipeName': recipeName,
              if (creditName != null && creditName.isNotEmpty)
                'creditName': creditName,
              if (appVersion != null) 'appVersion': appVersion,
              if (platform != null) 'platform': platform,
            }),
          )
          .timeout(_timeout);

      if (response.statusCode == 201) return FeedbackSendResult.sent;
      if (response.statusCode == 429) return FeedbackSendResult.rateLimited;
      return FeedbackSendResult.failed;
    } catch (_) {
      // 본문은 사용자가 쓴 내용이므로 로그나 예외 메시지에 싣지 않는다.
      return FeedbackSendResult.failed;
    }
  }

  void close() => _client.close();
}
