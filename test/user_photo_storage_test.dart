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

  test(
    'deleteUserPhoto removes a file that persistUserPhoto created',
    () async {
      final temp = await Directory.systemTemp.createTemp('suljanggo_photo_del');
      addTearDown(() => temp.delete(recursive: true));

      final source = File('${temp.path}/picked.png');
      await source.writeAsBytes([1, 2, 3, 4]);
      final savedPath = await persistUserPhoto(
        source.path,
        rootDirectory: temp,
      );
      expect(await File(savedPath).exists(), isTrue);

      await deleteUserPhoto(savedPath);

      expect(await File(savedPath).exists(), isFalse);
      // 원본은 그대로 두어야 한다. 사용자의 갤러리 파일이다.
      expect(await source.exists(), isTrue);
    },
  );

  test('deleteUserPhoto is a no-op for null, empty or missing paths', () async {
    final temp = await Directory.systemTemp.createTemp('suljanggo_photo_noop');
    addTearDown(() => temp.delete(recursive: true));

    // 던지지 않고 조용히 지나가야 술 삭제가 막히지 않는다.
    await deleteUserPhoto(null);
    await deleteUserPhoto('');
    await deleteUserPhoto('${temp.path}/owned_photos/gone.png');
  });

  test('deleteUserPhoto leaves files outside owned_photos alone', () async {
    final temp = await Directory.systemTemp.createTemp('suljanggo_photo_guard');
    addTearDown(() => temp.delete(recursive: true));

    // 앱이 만든 폴더가 아닌 곳의 파일은 건드리지 않는다.
    final outside = File('${temp.path}/gallery_original.png');
    await outside.writeAsBytes([9, 9]);

    await deleteUserPhoto(outside.path);

    expect(await outside.exists(), isTrue);
  });
}
