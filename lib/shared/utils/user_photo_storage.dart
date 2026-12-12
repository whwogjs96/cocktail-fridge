import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// 앱 소유 저장소에서 사용자 사진을 모아두는 폴더 이름.
const _photoDirectoryName = 'owned_photos';

/// Copies a user-selected image into app-owned storage and returns that stable
/// path. Image picker paths may point at temporary/provider-owned locations.
Future<String> persistUserPhoto(
  String sourcePath, {
  Directory? rootDirectory,
  DateTime? now,
}) async {
  final source = File(sourcePath);
  if (!await source.exists()) {
    throw FileSystemException('Selected photo does not exist', sourcePath);
  }

  final root = rootDirectory ?? await getApplicationDocumentsDirectory();
  final directory = Directory(p.join(root.path, _photoDirectoryName));
  await directory.create(recursive: true);

  final extension = _safeImageExtension(p.extension(sourcePath));
  final timestamp = (now ?? DateTime.now()).microsecondsSinceEpoch;
  final destination = File(
    p.join(directory.path, 'photo_$timestamp$extension'),
  );

  return (await source.copy(destination.path)).path;
}

/// Writes a photo downloaded from a cloud backup into app-owned storage.
Future<String> persistRestoredUserPhoto(
  Uint8List bytes, {
  String extension = '.jpg',
  Directory? rootDirectory,
  DateTime? now,
}) async {
  final root = rootDirectory ?? await getApplicationDocumentsDirectory();
  final directory = Directory(p.join(root.path, _photoDirectoryName));
  await directory.create(recursive: true);
  final safeExtension = _safeImageExtension(extension);
  final timestamp = (now ?? DateTime.now()).microsecondsSinceEpoch;
  final destination = File(
    p.join(directory.path, 'restored_$timestamp$safeExtension'),
  );
  await destination.writeAsBytes(bytes, flush: true);
  return destination.path;
}

/// 더 이상 쓰이지 않는 사용자 사진을 지운다.
///
/// 술을 삭제하거나 사진을 교체하면 앱 소유 저장소에 복사해둔 파일이 남는데,
/// 지우지 않으면 용량이 계속 쌓인다.
///
/// 이미 없는 파일이거나 지우지 못해도 예외를 던지지 않는다. 사진 정리가
/// 실패했다고 술 삭제 자체가 막히면 안 되기 때문이다. [persistUserPhoto]가
/// 만든 `owned_photos` 안의 파일만 지워 다른 경로를 건드리지 않는다.
Future<void> deleteUserPhoto(String? photoPath) async {
  if (photoPath == null || photoPath.isEmpty) return;
  if (p.basename(p.dirname(photoPath)) != _photoDirectoryName) return;

  try {
    final file = File(photoPath);
    if (await file.exists()) {
      await file.delete();
    }
  } on FileSystemException {
    // 정리 실패는 무시한다. 다음 기회에 지워지거나 그대로 남을 뿐이다.
  }
}

String _safeImageExtension(String extension) {
  final normalized = extension.toLowerCase();
  return switch (normalized) {
    '.jpg' || '.jpeg' || '.png' || '.heic' || '.webp' => normalized,
    _ => '.jpg',
  };
}
