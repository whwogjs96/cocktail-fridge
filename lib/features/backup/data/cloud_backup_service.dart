import '../../../shared/utils/user_photo_storage.dart';
import '../models/auth_session.dart';
import '../models/backup_snapshot.dart';
import 'backup_api.dart';
import 'local_backup_repository.dart';

class CloudBackupService {
  const CloudBackupService({required this.api, required this.local});

  final BackupApi api;
  final LocalBackupRepository local;

  Future<DateTime> backup(AuthSession session) async {
    final snapshot = await local.createSnapshot();
    final photoPaths = await local.photoPaths();
    return api.upload(session, snapshot, photoPaths);
  }

  Future<RemoteBackup?> fetch(AuthSession session) => api.fetch(session);

  Future<RemoteBackup> restore(AuthSession session) async {
    final remote = await api.fetch(session);
    if (remote == null) throw const BackupApiException('backup_not_found');
    final photoPaths = <String, String>{};
    try {
      for (final item in remote.snapshot.userIngredients) {
        if (!item.hasPhoto) continue;
        final photo = await api.downloadPhoto(session, item.instanceId);
        photoPaths[item.instanceId] = await persistRestoredUserPhoto(
          photo.bytes,
          extension: photo.extension,
        );
      }
      await local.restore(remote.snapshot, photoPaths);
      return remote;
    } catch (_) {
      for (final path in photoPaths.values) {
        await deleteUserPhoto(path);
      }
      rethrow;
    }
  }

  Future<void> delete(AuthSession session) => api.delete(session);
}
