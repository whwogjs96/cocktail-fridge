import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:cocktail_fridge/features/backup/data/backup_api.dart';
import 'package:cocktail_fridge/features/backup/models/auth_session.dart';
import 'package:cocktail_fridge/features/backup/models/backup_snapshot.dart';

void main() {
  test('uploads bottle photos before committing the backup snapshot', () async {
    final directory = await Directory.systemTemp.createTemp('backup-api-');
    addTearDown(() => directory.delete(recursive: true));
    final photo = File('${directory.path}/gin.jpg');
    await photo.writeAsBytes([1, 2, 3, 4]);

    final requests = <http.Request>[];
    final client = MockClient((request) async {
      requests.add(request);
      if (request.url.path.endsWith('/photos/bottle-1')) {
        return http.Response('', 204);
      }
      return http.Response(
        '{"ok":true,"updatedAt":"2026-12-12T00:00:00.000Z"}',
        200,
      );
    });
    final api = BackupApi(client: client, baseUrl: 'https://example.com');
    final session = AuthSession(
      accessToken: 'token',
      expiresAt: DateTime.utc(2099),
      userId: 'user-1',
      provider: AuthProvider.google,
    );
    final snapshot = BackupSnapshot(
      createdAt: DateTime.utc(2026, 12, 12),
      userIngredients: const [
        BackupIngredient(
          instanceId: 'bottle-1',
          ingredientId: 'gin',
          hasPhoto: true,
        ),
      ],
      favoriteRecipeIds: const ['gin_tonic'],
    );

    await api.upload(session, snapshot, {'bottle-1': photo.path});

    expect(requests, hasLength(2));
    expect(requests.first.url.path, '/me/backup/photos/bottle-1');
    expect(requests.first.bodyBytes, [1, 2, 3, 4]);
    expect(requests.first.headers['authorization'], 'Bearer token');
    expect(requests.last.url.path, '/me/backup');
    expect(requests.last.body, contains('"hasPhoto":true'));
  });
}
