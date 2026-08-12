import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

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
  final directory = Directory(p.join(root.path, 'owned_photos'));
  await directory.create(recursive: true);

  final extension = _safeImageExtension(p.extension(sourcePath));
  final timestamp = (now ?? DateTime.now()).microsecondsSinceEpoch;
  final destination = File(
    p.join(directory.path, 'photo_$timestamp$extension'),
  );

  return (await source.copy(destination.path)).path;
}

String _safeImageExtension(String extension) {
  final normalized = extension.toLowerCase();
  return switch (normalized) {
    '.jpg' || '.jpeg' || '.png' || '.heic' || '.webp' => normalized,
    _ => '.jpg',
  };
}
