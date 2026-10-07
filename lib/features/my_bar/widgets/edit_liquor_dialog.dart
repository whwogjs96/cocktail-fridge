import 'package:flutter/material.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/utils/abv_input.dart';
import '../../ingredients/models/user_ingredient.dart';

/// Shows a dialog to edit an owned liquor's product name and ABV. Returns the
/// updated [UserIngredient], or null if cancelled.
Future<UserIngredient?> showEditLiquorDialog(
  BuildContext context,
  UserIngredient userIngredient,
) {
  return showDialog<UserIngredient>(
    context: context,
    builder: (_) => _EditLiquorDialog(userIngredient: userIngredient),
  );
}

class _EditLiquorDialog extends StatefulWidget {
  const _EditLiquorDialog({required this.userIngredient});

  final UserIngredient userIngredient;

  @override
  State<_EditLiquorDialog> createState() => _EditLiquorDialogState();
}

class _EditLiquorDialogState extends State<_EditLiquorDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _abvController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.userIngredient.productName ?? '',
    );
    final abv = widget.userIngredient.abv;
    _abvController = TextEditingController(
      text: abv == null
          ? ''
          : (abv == abv.roundToDouble()
                ? abv.toStringAsFixed(0)
                : abv.toString()),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _abvController.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameController.text.trim();

    // A blank field clears the ABV; an unparseable one keeps what was stored,
    // so a stray keystroke can't drop a value the user never meant to change.
    final updated = switch (AbvInput.parse(_abvController.text)) {
      AbvValue(:final value) => widget.userIngredient.copyWith(
        productName: name.isEmpty ? null : name,
        abv: value,
      ),
      AbvCleared() => widget.userIngredient.copyWith(
        productName: name.isEmpty ? null : name,
        abv: null,
      ),
      AbvInvalid() => widget.userIngredient.copyWith(
        productName: name.isEmpty ? null : name,
      ),
    };
    Navigator.of(context).pop(updated);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(l10n.editLiquorTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              labelText: l10n.editProductNameLabel,
              hintText: l10n.editProductNameHint,
            ),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _abvController,
            decoration: InputDecoration(
              labelText: l10n.editAbvLabel,
              hintText: l10n.editAbvHint,
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: abvInputFormatters,
            onSubmitted: (_) => _save(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(onPressed: _save, child: Text(l10n.commonSave)),
      ],
    );
  }
}
