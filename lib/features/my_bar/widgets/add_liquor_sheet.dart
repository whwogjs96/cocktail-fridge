import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/utils/user_photo_storage.dart';
import '../../ingredients/models/ingredient.dart';
import '../../ingredients/models/user_ingredient.dart';

/// Bottom sheet to enter product name, ABV, and an optional photo for a liquor
/// being added. Returns the built [UserIngredient], or null if cancelled.
Future<UserIngredient?> showAddLiquorSheet(
  BuildContext context,
  Ingredient ingredient,
) {
  return showModalBottomSheet<UserIngredient>(
    context: context,
    isScrollControlled: true,
    builder: (_) =>
        SafeArea(top: false, child: _AddLiquorSheet(ingredient: ingredient)),
  );
}

class _AddLiquorSheet extends StatefulWidget {
  const _AddLiquorSheet({required this.ingredient});

  final Ingredient ingredient;

  @override
  State<_AddLiquorSheet> createState() => _AddLiquorSheetState();
}

class _AddLiquorSheetState extends State<_AddLiquorSheet> {
  final _nameController = TextEditingController();
  final _abvController = TextEditingController();
  String? _photoPath;
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _abvController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file != null) {
      setState(() => _photoPath = file.path);
    }
  }

  Future<void> _submit() async {
    if (_saving) return;
    final name = _nameController.text.trim();
    final abv = double.tryParse(_abvController.text.trim());
    final l10n = AppLocalizations.of(context);
    final photoPath = _photoPath;

    setState(() => _saving = true);
    String? persistedPhotoPath;
    try {
      if (photoPath != null) {
        persistedPhotoPath = await persistUserPhoto(photoPath);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.photoSaveFailed)));
      return;
    }

    if (!mounted) return;
    Navigator.of(context).pop(
      UserIngredient(
        // Placeholder; the caller assigns a real unique id.
        instanceId: '',
        ingredientId: widget.ingredient.id,
        productName: name.isEmpty ? null : name,
        abv: abv,
        photoPath: persistedPhotoPath,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.addSheetTitle(widget.ingredient.name),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                GestureDetector(
                  onTap: _pickPhoto,
                  child: Container(
                    width: 60,
                    height: 60,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: _photoPath != null
                        ? Image.file(File(_photoPath!), fit: BoxFit.cover)
                        : Icon(
                            Icons.photo_camera_outlined,
                            color: colorScheme.onSurfaceVariant,
                          ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  l10n.addPhotoOptional,
                  style: TextStyle(
                    fontSize: 12,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: l10n.addProductNameOptional,
              ),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _abvController,
              decoration: InputDecoration(labelText: l10n.addAbvOptional),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              ],
              onSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _saving ? null : _submit,
                child: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.addSubmit),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
