import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../l10n/generated/app_localizations.dart';

/// 사진을 어디서 가져올지 고르는 선택지.
enum PhotoSource { camera, gallery }

/// 촬영과 앨범 중 어디서 사진을 가져올지 묻는 시트를 띄운다.
///
/// 술을 등록하는 순간에는 보통 술병을 손에 들고 있으므로 촬영을 먼저 둔다.
/// 사용자가 시트를 닫으면 null을 돌려준다.
Future<PhotoSource?> showPhotoSourceSheet(BuildContext context) {
  final l10n = AppLocalizations.of(context);

  return showModalBottomSheet<PhotoSource>(
    context: context,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: Text(
              l10n.photoSourceTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: Text(l10n.photoSourceCamera),
            onTap: () => Navigator.of(context).pop(PhotoSource.camera),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: Text(l10n.photoSourceGallery),
            onTap: () => Navigator.of(context).pop(PhotoSource.gallery),
          ),
        ],
      ),
    ),
  );
}

/// 시트를 띄우고, 고른 곳에서 사진 한 장을 가져온다.
///
/// 고르지 않고 닫거나 사진 선택을 취소하면 null을 돌려준다. 권한이 거부되어
/// 사진을 가져오지 못한 경우에는 안내를 띄운다. 권한 거부는 취소와 똑같이
/// 조용히 끝나기 때문에, 알려주지 않으면 사용자는 버튼이 고장 난 줄 안다.
///
/// 돌려주는 경로는 아직 앱 저장소 밖의 원본이다. 저장을 누른 뒤에
/// [persistUserPhoto] 로 복사해야 한다.
Future<String?> pickPhotoWithSourceSheet(BuildContext context) async {
  final source = await showPhotoSourceSheet(context);
  if (source == null || !context.mounted) return null;

  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);

  try {
    final file = await ImagePicker().pickImage(
      source: switch (source) {
        PhotoSource.camera => ImageSource.camera,
        PhotoSource.gallery => ImageSource.gallery,
      },
      maxWidth: 2048,
      maxHeight: 2048,
      imageQuality: 88,
    );
    return file?.path;
  } on Exception {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(switch (source) {
            PhotoSource.camera => l10n.photoCameraDenied,
            PhotoSource.gallery => l10n.photoGalleryDenied,
          }),
        ),
      );
    return null;
  }
}
