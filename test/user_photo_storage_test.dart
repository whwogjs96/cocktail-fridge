import 'dart:io';

import 'package:cocktail_fridge/shared/utils/user_photo_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'persistUserPhoto copies selected image into app-owned storage',
    () async {
      final temp = await Directory.systemTemp.createTemp(
        'suljanggo_photo_test',
      );
      addTearDown(() => temp.delete(recursive: true));

      final source = File('${temp.path}/picked.png');
      await source.writeAsBytes([1, 2, 3, 4]);

      final savedPath = await persistUserPhoto(
        source.path,
        rootDirectory: temp,
        now: DateTime.fromMicrosecondsSinceEpoch(1234),
      );

      expect(savedPath, isNot(source.path));
      expect(savedPath, endsWith('/owned_photos/photo_1234.png'));
      expect(await File(savedPath).readAsBytes(), [1, 2, 3, 4]);
    },
  );
}
