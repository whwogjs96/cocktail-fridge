import 'package:flutter/material.dart';

import '../../../l10n/generated/app_localizations.dart';

/// 보유 재료를 지우기 전에 한 번 확인한다.
///
/// 삭제는 되돌릴 수 없고 등록한 사진까지 함께 사라지므로, 실수로 누른 것인지
/// 묻는다. 사용자가 삭제를 고르면 true, 취소하거나 바깥을 눌러 닫으면 false를
/// 돌려준다.
Future<bool> confirmDeleteIngredient(
  BuildContext context, {
  required String name,
}) async {
  final l10n = AppLocalizations.of(context);

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.deleteConfirmTitle),
      content: Text(l10n.deleteConfirmMessage(name)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
            foregroundColor: Theme.of(context).colorScheme.onError,
          ),
          child: Text(l10n.commonDelete),
        ),
      ],
    ),
  );

  return confirmed ?? false;
}
