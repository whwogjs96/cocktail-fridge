import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/privacy/privacy_policy.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../recipes/providers/recipe_providers.dart';
import '../data/auth_api.dart';
import '../data/backup_api.dart';
import '../data/social_sign_in_service.dart';
import '../models/auth_session.dart';
import '../providers/backup_providers.dart';

enum _BusyAction {
  signIn,
  backup,
  restore,
  deleteBackup,
  signOut,
  deleteAccount,
}

class CloudBackupScreen extends ConsumerStatefulWidget {
  const CloudBackupScreen({super.key});

  @override
  ConsumerState<CloudBackupScreen> createState() => _CloudBackupScreenState();
}

class _CloudBackupScreenState extends ConsumerState<CloudBackupScreen> {
  bool _collectionConsent = false;
  bool _transferConsent = false;
  bool _loadingRemote = false;
  String? _loadedUserId;
  DateTime? _remoteUpdatedAt;
  _BusyAction? _busy;

  bool get _consented => _collectionConsent && _transferConsent;

  void _loadRemoteWhenReady(AuthSession session) {
    if (_loadingRemote || _loadedUserId == session.userId) return;
    _loadedUserId = session.userId;
    _loadingRemote = true;
    Future<void>(() async {
      try {
        final remote = await ref
            .read(cloudBackupServiceProvider)
            .fetch(session);
        if (!mounted || _loadedUserId != session.userId) return;
        setState(() => _remoteUpdatedAt = remote?.updatedAt);
      } catch (_) {
        // Actions remain available and surface their own failures.
      } finally {
        if (mounted && _loadedUserId == session.userId) {
          setState(() => _loadingRemote = false);
        }
      }
    });
  }

  Future<void> _signIn(AuthProvider provider) async {
    if (!_consented || _busy != null) return;
    setState(() => _busy = _BusyAction.signIn);
    try {
      await ref.read(authControllerProvider.notifier).signIn(provider);
      if (mounted) {
        _showMessage(AppLocalizations.of(context).cloudLoginComplete);
      }
    } catch (error) {
      if (mounted) _showMessage(_errorMessage(error));
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  Future<void> _backup(AuthSession session) async {
    if (_busy != null) return;
    setState(() => _busy = _BusyAction.backup);
    try {
      final updatedAt = await ref
          .read(cloudBackupServiceProvider)
          .backup(session);
      if (!mounted) return;
      setState(() => _remoteUpdatedAt = updatedAt);
      _showMessage(AppLocalizations.of(context).cloudBackupComplete);
    } catch (error) {
      await _handleActionError(error);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  Future<void> _restore(AuthSession session) async {
    if (_busy != null) return;
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.cloudRestoreConfirmTitle),
        content: Text(l10n.cloudRestoreConfirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.cloudRestore),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = _BusyAction.restore);
    try {
      final remote = await ref
          .read(cloudBackupServiceProvider)
          .restore(session);
      ref.invalidate(userIngredientsProvider);
      ref.invalidate(favoritesProvider);
      if (!mounted) return;
      setState(() => _remoteUpdatedAt = remote.updatedAt);
      _showMessage(l10n.cloudRestoreComplete);
    } catch (error) {
      await _handleActionError(error);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  Future<void> _deleteBackup(AuthSession session) async {
    if (_busy != null || _remoteUpdatedAt == null) return;
    final l10n = AppLocalizations.of(context);
    final confirmed = await _confirm(
      title: l10n.cloudDeleteBackupConfirmTitle,
      message: l10n.cloudDeleteBackupConfirmMessage,
      action: l10n.cloudDeleteBackup,
    );
    if (!confirmed || !mounted) return;
    setState(() => _busy = _BusyAction.deleteBackup);
    try {
      await ref.read(cloudBackupServiceProvider).delete(session);
      if (!mounted) return;
      setState(() => _remoteUpdatedAt = null);
      _showMessage(l10n.cloudDeleteBackupComplete);
    } catch (error) {
      await _handleActionError(error);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  Future<void> _signOut() async {
    if (_busy != null) return;
    setState(() => _busy = _BusyAction.signOut);
    await ref.read(authControllerProvider.notifier).signOut();
    if (!mounted) return;
    setState(() {
      _busy = null;
      _loadedUserId = null;
      _remoteUpdatedAt = null;
    });
  }

  Future<void> _deleteAccount() async {
    if (_busy != null) return;
    final l10n = AppLocalizations.of(context);
    final confirmed = await _confirm(
      title: l10n.cloudDeleteAccountConfirmTitle,
      message: l10n.cloudDeleteAccountConfirmMessage,
      action: l10n.cloudDeleteAccount,
    );
    if (!confirmed || !mounted) return;
    setState(() => _busy = _BusyAction.deleteAccount);
    try {
      await ref.read(authControllerProvider.notifier).deleteAccount();
      if (!mounted) return;
      setState(() {
        _loadedUserId = null;
        _remoteUpdatedAt = null;
      });
      _showMessage(l10n.cloudDeleteAccountComplete);
    } catch (error) {
      await _handleActionError(error);
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  Future<bool> _confirm({
    required String title,
    required String message,
    required String action,
  }) async {
    final l10n = AppLocalizations.of(context);
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(title),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(l10n.commonCancel),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(action),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _handleActionError(Object error) async {
    if (error is BackupApiException && error.isUnauthorized) {
      await ref.read(authControllerProvider.notifier).clearInvalidSession();
    }
    if (mounted) _showMessage(_errorMessage(error));
  }

  String _errorMessage(Object error) {
    final l10n = AppLocalizations.of(context);
    final code = switch (error) {
      AuthApiException() => error.code,
      BackupApiException() => error.code,
      SocialSignInException() => error.code,
      _ => '',
    };
    return switch (code) {
      'google_not_configured' ||
      'auth_not_configured' => l10n.cloudAuthNotConfigured,
      'photo_storage_unavailable' => l10n.cloudPhotoStorageUnavailable,
      'storage_limit_reached' => l10n.cloudStorageLimitReached,
      'backup_not_found' => l10n.cloudNoBackup,
      'unauthorized' => l10n.cloudSessionExpired,
      _ => l10n.cloudActionFailed,
    };
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String _formatDate(BuildContext context, DateTime date) {
    final local = date.toLocal();
    final material = MaterialLocalizations.of(context);
    return '${material.formatMediumDate(local)} ${material.formatTimeOfDay(TimeOfDay.fromDateTime(local))}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final session = auth.value;
    if (session != null) _loadRemoteWhenReady(session);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.cloudBackupTitle,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: auth.isLoading && session == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: session == null
                  ? _signedOutContent(context, l10n)
                  : _signedInContent(context, l10n, session),
            ),
    );
  }

  List<Widget> _signedOutContent(BuildContext context, AppLocalizations l10n) {
    final colors = Theme.of(context).colorScheme;
    return [
      Icon(Icons.cloud_outlined, size: 48, color: colors.primary),
      const SizedBox(height: 16),
      Text(
        l10n.cloudBackupSignedOutTitle,
        textAlign: TextAlign.center,
        style: Theme.of(
          context,
        ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 8),
      Text(
        l10n.cloudBackupDescription,
        textAlign: TextAlign.center,
        style: TextStyle(color: colors.onSurfaceVariant),
      ),
      const SizedBox(height: 28),
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        value: _collectionConsent,
        title: Text(l10n.cloudCollectionConsent),
        controlAffinity: ListTileControlAffinity.leading,
        onChanged: _busy == null
            ? (value) => setState(() => _collectionConsent = value ?? false)
            : null,
      ),
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        value: _transferConsent,
        title: Text(l10n.cloudTransferConsent),
        controlAffinity: ListTileControlAffinity.leading,
        onChanged: _busy == null
            ? (value) => setState(() => _transferConsent = value ?? false)
            : null,
      ),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton(
          onPressed: openPrivacyPolicy,
          child: Text(l10n.privacyPolicyOpen),
        ),
      ),
      const SizedBox(height: 12),
      FilledButton.icon(
        onPressed: _consented && _busy == null
            ? () => _signIn(AuthProvider.google)
            : null,
        icon: const Icon(Icons.g_mobiledata),
        label: Text(l10n.cloudGoogleLogin),
      ),
      if (defaultTargetPlatform == TargetPlatform.iOS) ...[
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _consented && _busy == null
              ? () => _signIn(AuthProvider.apple)
              : null,
          icon: const Icon(Icons.apple),
          label: Text(l10n.cloudAppleLogin),
        ),
      ],
      if (_busy == _BusyAction.signIn) ...[
        const SizedBox(height: 18),
        const Center(child: CircularProgressIndicator()),
      ],
    ];
  }

  List<Widget> _signedInContent(
    BuildContext context,
    AppLocalizations l10n,
    AuthSession session,
  ) {
    final colors = Theme.of(context).colorScheme;
    final accountLabel =
        session.email ??
        switch (session.provider) {
          AuthProvider.google => l10n.cloudGoogleAccount,
          AuthProvider.apple => l10n.cloudAppleAccount,
        };
    return [
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: CircleAvatar(
          backgroundColor: colors.primaryContainer,
          child: Icon(Icons.person_outline, color: colors.onPrimaryContainer),
        ),
        title: Text(accountLabel),
        subtitle: Text(l10n.cloudLoggedIn),
      ),
      const Divider(height: 32),
      Text(
        l10n.cloudBackupStatus,
        style: Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 8),
      Text(
        _loadingRemote
            ? l10n.cloudCheckingBackup
            : _remoteUpdatedAt == null
            ? l10n.cloudNoBackup
            : l10n.cloudLastBackup(_formatDate(context, _remoteUpdatedAt!)),
        style: TextStyle(color: colors.onSurfaceVariant),
      ),
      const SizedBox(height: 24),
      FilledButton.icon(
        onPressed: _busy == null ? () => _backup(session) : null,
        icon: const Icon(Icons.cloud_upload_outlined),
        label: Text(l10n.cloudBackupNow),
      ),
      const SizedBox(height: 10),
      OutlinedButton.icon(
        onPressed: _busy == null && _remoteUpdatedAt != null
            ? () => _restore(session)
            : null,
        icon: const Icon(Icons.cloud_download_outlined),
        label: Text(l10n.cloudRestore),
      ),
      if (_busy != null) ...[
        const SizedBox(height: 18),
        const Center(child: CircularProgressIndicator()),
      ],
      const SizedBox(height: 28),
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.logout),
        title: Text(l10n.cloudLogout),
        onTap: _busy == null ? _signOut : null,
      ),
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(Icons.delete_outline, color: colors.error),
        title: Text(
          l10n.cloudDeleteBackup,
          style: TextStyle(color: colors.error),
        ),
        enabled: _remoteUpdatedAt != null && _busy == null,
        onTap: () => _deleteBackup(session),
      ),
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(Icons.person_remove_outlined, color: colors.error),
        title: Text(
          l10n.cloudDeleteAccount,
          style: TextStyle(color: colors.error),
        ),
        enabled: _busy == null,
        onTap: _deleteAccount,
      ),
    ];
  }
}
