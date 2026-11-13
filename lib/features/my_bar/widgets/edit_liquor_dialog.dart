import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/utils/abv_input.dart';
import '../../../shared/utils/user_photo_storage.dart';
import '../../ingredients/models/user_ingredient.dart';

/// Shows a dialog to edit an owned liquor's product name, ABV and photo.
/// Returns the updated [UserIngredient], or null if cancelled.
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

  /// 화면에 보여줄 사진 경로. 저장된 파일일 수도 있고, 방금 고른 갤러리
  /// 원본일 수도 있다. 앱 저장소로 복사하는 것은 저장을 누른 뒤에 한다.
  String? _photoPath;

  /// 사진을 새로 고른 경우에만 true. 저장할 때 복사가 필요한지 가린다.
  bool _photoPicked = false;

  bool _saving = false;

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
    _photoPath = widget.userIngredient.photoPath;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _abvController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final file = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (file == null || !mounted) return;
    setState(() {
      _photoPath = file.path;
      _photoPicked = true;
    });
  }

  void _removePhoto() {
    setState(() {
      _photoPath = null;
      _photoPicked = false;
    });
  }

  Future<void> _save() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    // 새로 고른 사진은 저장을 누른 지금 앱 저장소로 복사한다. 고르자마자
    // 복사하면 취소했을 때 쓰이지 않는 파일이 남는다.
    var photoPath = _photoPath;
    if (_photoPicked && photoPath != null) {
      setState(() => _saving = true);
      try {
        photoPath = await persistUserPhoto(photoPath);
      } catch (_) {
        if (!mounted) return;
        setState(() => _saving = false);
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l10n.photoSaveFailed)));
        return;
      }
      if (!mounted) return;
    }

    final name = _nameController.text.trim();

    // A blank field clears the ABV; an unparseable one keeps what was stored,
    // so a stray keystroke can't drop a value the user never meant to change.
    final base = widget.userIngredient.copyWith(
      productName: name.isEmpty ? null : name,
      photoPath: photoPath,
    );
    final updated = switch (AbvInput.parse(_abvController.text)) {
      AbvValue(:final value) => base.copyWith(abv: value),
      AbvCleared() => base.copyWith(abv: null),
      AbvInvalid() => base,
    };
    navigator.pop(updated);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(l10n.editLiquorTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PhotoField(
              photoPath: _photoPath,
              onPick: _saving ? null : _pickPhoto,
              onRemove: _saving ? null : _removePhoto,
            ),
            const SizedBox(height: 16),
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
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: abvInputFormatters,
              onSubmitted: (_) => _save(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.commonSave),
        ),
      ],
    );
  }
}

/// 사진 미리보기와 변경·제거 버튼. 사진이 없으면 추가 버튼만 보여준다.
class _PhotoField extends StatelessWidget {
  const _PhotoField({
    required this.photoPath,
    required this.onPick,
    required this.onRemove,
  });

  final String? photoPath;
  final VoidCallback? onPick;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final path = photoPath;

    return Row(
      children: [
        GestureDetector(
          onTap: onPick,
          child: Container(
            width: 60,
            height: 60,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: path == null
                ? Icon(
                    Icons.photo_camera_outlined,
                    color: colorScheme.onSurfaceVariant,
                  )
                : Image.file(
                    File(path),
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Icon(
                      Icons.broken_image_outlined,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextButton(
                onPressed: onPick,
                child: Text(
                  path == null ? l10n.editPhotoAdd : l10n.editPhotoChange,
                ),
              ),
              if (path != null)
                TextButton(
                  onPressed: onRemove,
                  style: TextButton.styleFrom(
                    foregroundColor: colorScheme.error,
                  ),
                  child: Text(l10n.editPhotoRemove),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
