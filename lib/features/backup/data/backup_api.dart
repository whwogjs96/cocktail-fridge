import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;

import '../../../core/sync/api_config.dart';
import '../models/auth_session.dart';
import '../models/backup_snapshot.dart';

class BackupApiException implements Exception {
  const BackupApiException(this.code, {this.statusCode});
  final String code;
  final int? statusCode;
  bool get isUnauthorized => statusCode == 401;
}

class DownloadedPhoto {
  const DownloadedPhoto({required this.bytes, required this.extension});
  final Uint8List bytes;
  final String extension;
}

class BackupApi {
  BackupApi({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final http.Client _client;
  final String _baseUrl;
  static const _timeout = Duration(seconds: 60);

  Future<DateTime> upload(
    AuthSession session,
    BackupSnapshot snapshot,
    Map<String, String> photoPaths,
  ) async {
    for (final entry in photoPaths.entries) {
      await _uploadPhoto(session, entry.key, entry.value);
    }

    final response = await _client
        .put(
          Uri.parse('$_baseUrl/me/backup'),
          headers: {..._headers(session), 'content-type': 'application/json'},
          body: jsonEncode(snapshot.toJson()),
        )
        .timeout(_timeout);
    final body = _json(response);
    if (response.statusCode != 200) {
      throw BackupApiException(
        body['error'] as String? ?? 'backup_failed',
        statusCode: response.statusCode,
      );
    }
    return DateTime.parse(body['updatedAt'] as String);
  }

  Future<void> _uploadPhoto(
    AuthSession session,
    String instanceId,
    String photoPath,
  ) async {
    final extension = p.extension(photoPath).toLowerCase();
    final bytes = await File(photoPath).readAsBytes();
    final response = await _client
        .put(
          Uri.parse(
            '$_baseUrl/me/backup/photos/${Uri.encodeComponent(instanceId)}',
          ),
          headers: {
            ..._headers(session),
            'content-type': _contentType(extension),
            'x-photo-extension': extension,
          },
          body: bytes,
        )
        .timeout(_timeout);
    if (response.statusCode != 204) {
      final body = _json(response);
      throw BackupApiException(
        body['error'] as String? ?? 'photo_upload_failed',
        statusCode: response.statusCode,
      );
    }
  }

  String _contentType(String extension) => switch (extension) {
    '.png' => 'image/png',
    '.webp' => 'image/webp',
    '.heic' => 'image/heic',
    _ => 'image/jpeg',
  };

  Future<RemoteBackup?> fetch(AuthSession session) async {
    final response = await _client
        .get(Uri.parse('$_baseUrl/me/backup'), headers: _headers(session))
        .timeout(_timeout);
    if (response.statusCode == 404) return null;
    final body = _json(response);
    if (response.statusCode != 200) {
      throw BackupApiException(
        body['error'] as String? ?? 'backup_fetch_failed',
        statusCode: response.statusCode,
      );
    }
    return RemoteBackup(
      snapshot: BackupSnapshot.fromJson(
        (body['backup'] as Map).cast<String, Object?>(),
      ),
      updatedAt: DateTime.parse(body['updatedAt'] as String),
    );
  }

  Future<DownloadedPhoto> downloadPhoto(
    AuthSession session,
    String instanceId,
  ) async {
    final response = await _client
        .get(
          Uri.parse(
            '$_baseUrl/me/backup/photos/${Uri.encodeComponent(instanceId)}',
          ),
          headers: _headers(session),
        )
        .timeout(_timeout);
    if (response.statusCode != 200) {
      final body = _json(response);
      throw BackupApiException(
        body['error'] as String? ?? 'photo_download_failed',
        statusCode: response.statusCode,
      );
    }
    final rawExtension = response.headers['x-photo-extension'] ?? '.jpg';
    final extension =
        RegExp(
          r'^\.(jpg|jpeg|png|webp|heic)$',
        ).hasMatch(rawExtension.toLowerCase())
        ? rawExtension.toLowerCase()
        : '.jpg';
    return DownloadedPhoto(bytes: response.bodyBytes, extension: extension);
  }

  Future<void> delete(AuthSession session) async {
    final response = await _client
        .delete(Uri.parse('$_baseUrl/me/backup'), headers: _headers(session))
        .timeout(_timeout);
    if (response.statusCode != 204) {
      final body = _json(response);
      throw BackupApiException(
        body['error'] as String? ?? 'backup_delete_failed',
        statusCode: response.statusCode,
      );
    }
  }

  Map<String, String> _headers(AuthSession session) => {
    'authorization': 'Bearer ${session.accessToken}',
  };

  Map<String, Object?> _json(http.Response response) {
    if (response.bodyBytes.isEmpty) return const {};
    try {
      return (jsonDecode(utf8.decode(response.bodyBytes)) as Map)
          .cast<String, Object?>();
    } catch (_) {
      return const {};
    }
  }

  void close() => _client.close();
}
