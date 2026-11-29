import 'package:flutter/material.dart';

import '../../core/privacy/privacy_policy.dart';
import '../../l10n/generated/app_localizations.dart';

class PrivacyConsentSection extends StatelessWidget {
  const PrivacyConsentSection({
    super.key,
    required this.collectionAccepted,
    required this.overseasTransferAccepted,
    required this.enabled,
    required this.onCollectionChanged,
    required this.onOverseasTransferChanged,
  });

  final bool collectionAccepted;
  final bool overseasTransferAccepted;
  final bool enabled;
  final ValueChanged<bool> onCollectionChanged;
  final ValueChanged<bool> onOverseasTransferChanged;

  Future<void> _openPolicy(BuildContext context) async {
    final opened = await openPrivacyPolicy();
    if (!context.mounted || opened) return;

    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.settingsPrivacyFailed)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final detailStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(),
        const SizedBox(height: 12),
        Text(
          l10n.privacyConsentTitle,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(l10n.privacyCollectionSummary, style: detailStyle),
        CheckboxListTile(
          key: const Key('privacy-collection-consent'),
          value: collectionAccepted,
          enabled: enabled,
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(l10n.privacyCollectionConsent),
          onChanged: (value) => onCollectionChanged(value ?? false),
        ),
        Text(l10n.privacyTransferSummary, style: detailStyle),
        CheckboxListTile(
          key: const Key('privacy-overseas-consent'),
          value: overseasTransferAccepted,
          enabled: enabled,
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(l10n.privacyTransferConsent),
          onChanged: (value) => onOverseasTransferChanged(value ?? false),
        ),
        Text(l10n.privacyConsentRefusalNote, style: detailStyle),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: enabled ? () => _openPolicy(context) : null,
            icon: const Icon(Icons.open_in_new, size: 18),
            label: Text(l10n.privacyPolicyOpen),
          ),
        ),
      ],
    );
  }
}
