import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../recipes/providers/recipe_providers.dart';
import '../data/auth_api.dart';
import '../data/auth_session_store.dart';
import '../data/backup_api.dart';
import '../data/cloud_backup_service.dart';
import '../data/local_backup_repository.dart';
import '../data/social_sign_in_service.dart';
import '../models/auth_session.dart';

final authSessionStoreProvider = Provider<AuthSessionStore>(
  (ref) => AuthSessionStore(),
);

final authApiProvider = Provider<AuthApi>((ref) {
  final api = AuthApi();
  ref.onDispose(api.close);
  return api;
});

final socialSignInServiceProvider = Provider<SocialSignInService>(
  (ref) => SocialSignInService(),
);

final backupApiProvider = Provider<BackupApi>((ref) {
  final api = BackupApi();
  ref.onDispose(api.close);
  return api;
});

final localBackupRepositoryProvider = Provider<LocalBackupRepository>(
  (ref) => LocalBackupRepository(ref.watch(databaseProvider)),
);

final cloudBackupServiceProvider = Provider<CloudBackupService>(
  (ref) => CloudBackupService(
    api: ref.watch(backupApiProvider),
    local: ref.watch(localBackupRepositoryProvider),
  ),
);

class AuthController extends AsyncNotifier<AuthSession?> {
  @override
  Future<AuthSession?> build() async {
    final store = ref.read(authSessionStoreProvider);
    final stored = await store.read();
    if (stored == null) return null;
    if (stored.isExpired) {
      await store.clear();
      return null;
    }
    try {
      await ref.read(authApiProvider).verifySession(stored);
    } on AuthApiException catch (error) {
      if (error.isUnauthorized) {
        await store.clear();
        return null;
      }
      // Keep an unexpired local session when the server is temporarily offline.
    } catch (_) {
      // Network failures do not invalidate a locally stored session.
    }
    return stored;
  }

  Future<void> signIn(AuthProvider provider) async {
    final previous = state.value;
    state = const AsyncLoading();
    try {
      final social = ref.read(socialSignInServiceProvider);
      final credential = switch (provider) {
        AuthProvider.google => await social.signInWithGoogle(),
        AuthProvider.apple => await social.signInWithApple(),
      };
      final session = await ref.read(authApiProvider).createSession(credential);
      await ref.read(authSessionStoreProvider).write(session);
      state = AsyncData(session);
    } catch (error, stackTrace) {
      state = AsyncData(previous);
      Error.throwWithStackTrace(error, stackTrace);
    }
  }

  Future<void> signOut() async {
    final session = state.value;
    if (session == null) return;
    try {
      await ref.read(authApiProvider).revokeSession(session);
    } catch (_) {
      // Local sign-out must still work while offline.
    }
    await ref.read(authSessionStoreProvider).clear();
    await ref.read(socialSignInServiceProvider).signOut(session.provider);
    state = const AsyncData(null);
  }

  Future<void> deleteAccount() async {
    final session = state.value;
    if (session == null) return;
    await ref.read(authApiProvider).deleteAccount(session);
    await ref.read(authSessionStoreProvider).clear();
    await ref.read(socialSignInServiceProvider).signOut(session.provider);
    state = const AsyncData(null);
  }

  Future<void> clearInvalidSession() async {
    await ref.read(authSessionStoreProvider).clear();
    state = const AsyncData(null);
  }
}

final authControllerProvider =
    AsyncNotifierProvider<AuthController, AuthSession?>(AuthController.new);
