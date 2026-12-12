import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/sync/api_config.dart';
import '../models/auth_session.dart';
import 'social_sign_in_service.dart';

class AuthApiException implements Exception {
  const AuthApiException(this.code, {this.statusCode});
  final String code;
  final int? statusCode;
  bool get isUnauthorized => statusCode == 401;
}

class AuthApi {
  AuthApi({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final http.Client _client;
  final String _baseUrl;
  static const _timeout = Duration(seconds: 20);

  Future<AuthSession> createSession(SocialCredential credential) async {
    final response = await _client
        .post(
          Uri.parse('$_baseUrl/auth/session'),
          headers: {'content-type': 'application/json'},
          body: jsonEncode({
            'provider': credential.provider.name,
            'idToken': credential.idToken,
            'nonce': credential.nonce,
            'consentVersion': 1,
          }),
        )
        .timeout(_timeout);
    final body = _json(response);
    if (response.statusCode != 201) {
      throw AuthApiException(
        body['error'] as String? ?? 'authentication_failed',
        statusCode: response.statusCode,
      );
    }
    final user = (body['user'] as Map).cast<String, Object?>();
    return AuthSession(
      accessToken: body['accessToken'] as String,
      expiresAt: DateTime.parse(body['expiresAt'] as String),
      userId: user['id'] as String,
      email: user['email'] as String?,
      provider: AuthProvider.values.byName(user['provider'] as String),
    );
  }

  Future<void> verifySession(AuthSession session) async {
    final response = await _client
        .get(Uri.parse('$_baseUrl/me'), headers: _authorization(session))
        .timeout(_timeout);
    if (response.statusCode != 200) {
      final body = _json(response);
      throw AuthApiException(
        body['error'] as String? ?? 'session_failed',
        statusCode: response.statusCode,
      );
    }
  }

  Future<void> revokeSession(AuthSession session) async {
    await _client
        .delete(
          Uri.parse('$_baseUrl/auth/session'),
          headers: _authorization(session),
        )
        .timeout(_timeout);
  }

  Future<void> deleteAccount(AuthSession session) async {
    final response = await _client
        .delete(
          Uri.parse('$_baseUrl/me/account'),
          headers: _authorization(session),
        )
        .timeout(_timeout);
    if (response.statusCode != 204) {
      final body = _json(response);
      throw AuthApiException(
        body['error'] as String? ?? 'account_delete_failed',
        statusCode: response.statusCode,
      );
    }
  }

  Map<String, String> _authorization(AuthSession session) => {
    'authorization': 'Bearer ${session.accessToken}',
  };

  Map<String, Object?> _json(http.Response response) {
    if (response.bodyBytes.isEmpty) return const {};
    return (jsonDecode(utf8.decode(response.bodyBytes)) as Map)
        .cast<String, Object?>();
  }

  void close() => _client.close();
}
