import 'package:flutter/material.dart';

import '../../../core/feedback/feedback_api.dart';
import '../../../core/submissions/submission_service.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/utils/system_bar_insets.dart';
import '../../../shared/widgets/privacy_consent_section.dart';

/// 문의를 적어 보내는 화면.
///
/// 로그인 없이 쓰므로 이메일은 선택이다. 답장이 필요한 사람만 적게 한다.
class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key, this.api, this.submissionService});

  /// 테스트에서 가짜 API를 넣기 위한 통로.
  final FeedbackApi? api;
  final SubmissionService? submissionService;

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  final _messageController = TextEditingController();
  final _emailController = TextEditingController();
  late final FeedbackApi _api = widget.api ?? FeedbackApi();
  late final SubmissionService _submissionService =
      widget.submissionService ?? SubmissionService();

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

    final email = _emailController.text.trim();
    setState(() => _sending = true);

    final result = await _submissionService.send(
      failureResult: FeedbackSendResult.failed,
      submit: (metadata) => _api.send(
        message: message,
        email: email,
        deviceId: metadata.deviceId,
        appVersion: metadata.appVersion,
        platform: metadata.platform,
      ),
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
