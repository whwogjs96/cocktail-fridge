import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../../core/sync/api_config.dart';
import '../models/auth_session.dart';

class SocialCredential {
  const SocialCredential({
    required this.provider,
    required this.idToken,
    this.nonce,
  });

  final AuthProvider provider;
  final String idToken;
  final String? nonce;
}

class SocialSignInException implements Exception {
  const SocialSignInException(this.code);
  final String code;
}

class SocialSignInService {
  bool _googleInitialized = false;

  Future<SocialCredential> signInWithGoogle() async {
    final serverClientId = ApiConfig.googleServerClientId;
    if (serverClientId.isEmpty) {
      throw const SocialSignInException('google_not_configured');
    }
    if (!_googleInitialized) {
      final iosClientId = ApiConfig.googleIosClientId;
      await GoogleSignIn.instance.initialize(
        clientId:
            defaultTargetPlatform == TargetPlatform.iOS &&
                iosClientId.isNotEmpty
            ? iosClientId
            : null,
        serverClientId: serverClientId,
      );
      _googleInitialized = true;
    }
    final account = await GoogleSignIn.instance.authenticate();
    final idToken = account.authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw const SocialSignInException('missing_id_token');
    }
    return SocialCredential(provider: AuthProvider.google, idToken: idToken);
  }

  Future<SocialCredential> signInWithApple() async {
    if (defaultTargetPlatform != TargetPlatform.iOS) {
      throw const SocialSignInException('apple_not_supported');
    }
    final nonce = _randomNonce();
    final credential = await SignInWithApple.getAppleIDCredential(
      scopes: const [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
      nonce: nonce,
    );
    final idToken = credential.identityToken;
    if (idToken == null || idToken.isEmpty) {
      throw const SocialSignInException('missing_id_token');
    }
    return SocialCredential(
      provider: AuthProvider.apple,
      idToken: idToken,
      nonce: nonce,
    );
  }

  Future<void> signOut(AuthProvider provider) async {
    if (provider == AuthProvider.google && _googleInitialized) {
      await GoogleSignIn.instance.signOut();
    }
  }

  String _randomNonce() {
    final random = Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));
    return base64UrlEncode(bytes).replaceAll('=', '');
  }
}
