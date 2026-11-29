import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../core/feedback/device_id.dart';
import '../../../core/feedback/feedback_api.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/utils/system_bar_insets.dart';
import '../../../shared/widgets/privacy_consent_section.dart';

/// 문의를 적어 보내는 화면.
///
/// 로그인 없이 쓰므로 이메일은 선택이다. 답장이 필요한 사람만 적게 한다.
class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key, this.api});

  /// 테스트에서 가짜 API를 넣기 위한 통로.
  final FeedbackApi? api;

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  final _messageController = TextEditingController();
  final _emailController = TextEditingController();
  late final FeedbackApi _api = widget.api ?? FeedbackApi();

  bool _sending = false;
  bool _collectionAccepted = false;
  bool _overseasTransferAccepted = false;

  @override
  void dispose() {
    _messageController.dispose();
    _emailController.dispose();
    // 화면이 직접 만든 클라이언트만 닫는다. 바깥에서 받은 것은 그쪽 몫이다.
    if (widget.api == null) _api.close();
    super.dispose();
  }

  String _platformName() {
    if (kIsWeb) return 'web';
    if (Platform.isAndroid) return 'android';
    if (Platform.isIOS) return 'ios';
    if (Platform.isMacOS) return 'macos';
    return 'other';
  }

  /// 앱 버전을 읽는다. 실패하거나 느리면 null 을 돌려준다.
  Future<String?> _readAppVersion() async {
    try {
      final info = await PackageInfo.fromPlatform().timeout(
        const Duration(seconds: 2),
      );
      return info.version;
    } catch (_) {
      return null;
    }
  }

  Future<void> _send() async {
    if (_sending) return;

    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final message = _messageController.text.trim();
    if (message.isEmpty) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.contactEmptyMessage)));
      return;
    }

    if (!_collectionAccepted || !_overseasTransferAccepted) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.privacyConsentRequired)));
      return;
    }

    setState(() => _sending = true);

    // 앱 버전은 있으면 좋은 참고 정보일 뿐이다. 이걸 읽다가 막히면 문의
    // 자체가 나가지 못하므로, 짧게 기다려보고 안 되면 그냥 비워서 보낸다.
    final appVersion = await _readAppVersion();

    final result = await _api.send(
      message: message,
      email: _emailController.text.trim(),
      deviceId: await loadOrCreateDeviceId(),
      appVersion: appVersion,
      platform: _platformName(),
    );

    if (!mounted) return;
    setState(() => _sending = false);

    if (result == FeedbackSendResult.sent) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.contactSent)));
      navigator.pop();
      return;
    }

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(switch (result) {
            FeedbackSendResult.rateLimited => l10n.contactRateLimited,
            FeedbackSendResult.invalidEmail => l10n.contactInvalidEmail,
            _ => l10n.contactFailed,
          }),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.contactTitle)),
      body: SafeArea(
        child: ListView(
          padding: bottomSafePadding(
            context,
            base: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          ),
          children: [
            TextField(
              controller: _messageController,
              enabled: !_sending,
              maxLines: 8,
              maxLength: 2000,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.contactMessageLabel,
                hintText: l10n.contactMessageHint,
                alignLabelWithHint: true,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _emailController,
              enabled: !_sending,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              decoration: InputDecoration(
                labelText: l10n.contactEmailLabel,
                hintText: l10n.contactEmailHint,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.contactEmailNote,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            PrivacyConsentSection(
              collectionAccepted: _collectionAccepted,
              overseasTransferAccepted: _overseasTransferAccepted,
              enabled: !_sending,
              onCollectionChanged: (value) =>
                  setState(() => _collectionAccepted = value),
              onOverseasTransferChanged: (value) =>
                  setState(() => _overseasTransferAccepted = value),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _sending ? null : _send,
              child: _sending
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.contactSend),
            ),
          ],
        ),
      ),
    );
  }
}
