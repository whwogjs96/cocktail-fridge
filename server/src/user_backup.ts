export interface BackupIngredient {
  instanceId: string;
  ingredientId: string;
  productName: string | null;
  abv: number | null;
  addedAt: string | null;
  memo: string | null;
  hasPhoto: boolean;
}

export interface BackupPayload {
  schemaVersion: 1;
  createdAt: string;
  userIngredients: BackupIngredient[];
  favoriteRecipeIds: string[];
}

export interface StoredPhoto {
  userId: string;
  instanceId: string;
  objectKey: string;
  sizeBytes: number;
  uploadedAt: string;
  updatedAt: string;
  referencedAt: string | null;
}

export type BackupValidation =
  | { ok: true; value: BackupPayload }
  | { ok: false; error: string };

const instanceIdPattern = /^[A-Za-z0-9_-]{1,128}$/;
const catalogIdPattern = /^[A-Za-z0-9_.-]{1,128}$/;
// Keep a 2 GiB margin below R2's 10 GB-month free storage allowance.
export const maxPhotoStorageBytes = 8 * 1024 * 1024 * 1024;
export const maxPhotoBytes = 10 * 1024 * 1024;
const staleUploadAgeMs = 24 * 60 * 60 * 1000;

function optionalString(value: unknown, maxLength: number): value is string | null {
  return value === null || (typeof value === 'string' && value.length <= maxLength);
}

export function validateBackupPayload(value: unknown): BackupValidation {
  if (!value || typeof value !== 'object') return { ok: false, error: 'invalid_backup' };
  const payload = value as Record<string, unknown>;
  if (payload.schemaVersion !== 1 || typeof payload.createdAt !== 'string') {
    return { ok: false, error: 'unsupported_backup_schema' };
  }
  if (!Array.isArray(payload.userIngredients) || payload.userIngredients.length > 500) {
    return { ok: false, error: 'invalid_backup' };
  }
  if (!Array.isArray(payload.favoriteRecipeIds) || payload.favoriteRecipeIds.length > 2000) {
    return { ok: false, error: 'invalid_backup' };
  }

  const seen = new Set<string>();
  const userIngredients: BackupIngredient[] = [];
  for (const raw of payload.userIngredients) {
    if (!raw || typeof raw !== 'object') return { ok: false, error: 'invalid_backup' };
    const item = raw as Record<string, unknown>;
    if (
      typeof item.instanceId !== 'string' ||
      !instanceIdPattern.test(item.instanceId) ||
      seen.has(item.instanceId) ||
      typeof item.ingredientId !== 'string' ||
      !catalogIdPattern.test(item.ingredientId) ||
      !optionalString(item.productName, 200) ||
      !(item.abv === null || (typeof item.abv === 'number' && item.abv >= 0 && item.abv <= 100)) ||
      !optionalString(item.addedAt, 64) ||
      !optionalString(item.memo, 2000) ||
      typeof item.hasPhoto !== 'boolean'
    ) {
      return { ok: false, error: 'invalid_backup' };
    }
    seen.add(item.instanceId);
    userIngredients.push(item as unknown as BackupIngredient);
  }

  const favoriteRecipeIds: string[] = [];
  for (const id of payload.favoriteRecipeIds) {
    if (typeof id !== 'string' || !catalogIdPattern.test(id)) {
      return { ok: false, error: 'invalid_backup' };
    }
    favoriteRecipeIds.push(id);
  }

  return {
    ok: true,
    value: {
      schemaVersion: 1,
      createdAt: payload.createdAt,
      userIngredients,
      favoriteRecipeIds: [...new Set(favoriteRecipeIds)],
    },
  };
}

export function photoObjectKey(userId: string, instanceId: string): string {
  return `users/${userId}/${instanceId}`;
}

export function validInstanceId(value: string): boolean {
  return instanceIdPattern.test(value);
}

export function photoExtension(
  requestedExtension: string | null | undefined,
  contentType: string,
): string {
  const normalized = requestedExtension?.toLowerCase();
  if (normalized && /^\.(jpe?g|png|webp|heic)$/.test(normalized)) {
    return normalized === '.jpeg' ? '.jpg' : normalized;
  }
  switch (contentType.toLowerCase()) {
    case 'image/png': return '.png';
    case 'image/webp': return '.webp';
    case 'image/heic': return '.heic';
    default: return '.jpg';
  }
}

export function allowedPhoto(contentType: string, byteLength: number): boolean {
  if (byteLength <= 0 || byteLength > maxPhotoBytes) return false;
  return contentType === '' || contentType === 'application/octet-stream' ||
    ['image/jpeg', 'image/png', 'image/webp', 'image/heic'].includes(contentType.toLowerCase());
}

function storedPhotoFromRow(row: Record<string, unknown>): StoredPhoto {
  return {
    userId: row.user_id as string,
    instanceId: row.instance_id as string,
    objectKey: row.object_key as string,
    sizeBytes: row.size_bytes as number,
    uploadedAt: row.uploaded_at as string,
    updatedAt: row.updated_at as string,
    referencedAt: row.referenced_at as string | null,
  };
}

export async function reservePhotoStorage(
  db: D1Database,
  userId: string,
  instanceId: string,
  objectKey: string,
  sizeBytes: number,
  now: string,
): Promise<StoredPhoto | null> {
  const previousRow = await db.prepare(
    `SELECT user_id, instance_id, object_key, size_bytes,
            uploaded_at, updated_at, referenced_at
     FROM user_backup_photos
     WHERE user_id = ? AND instance_id = ?`,
  ).bind(userId, instanceId).first<Record<string, unknown>>();

  try {
    await db.prepare(
      `INSERT INTO user_backup_photos (
         user_id, instance_id, object_key, size_bytes,
         uploaded_at, updated_at, referenced_at
       ) VALUES (?, ?, ?, ?, ?, ?, NULL)
       ON CONFLICT(user_id, instance_id) DO UPDATE SET
         object_key = excluded.object_key,
         size_bytes = excluded.size_bytes,
         updated_at = excluded.updated_at`,
    ).bind(userId, instanceId, objectKey, sizeBytes, now, now).run();
  } catch (error) {
    const message = error instanceof Error ? error.message : '';
    if (message.includes('CHECK constraint failed')) {
      throw new Error('storage_limit_reached');
    }
    throw error;
  }

  return previousRow ? storedPhotoFromRow(previousRow) : null;
}

export async function rollbackPhotoStorage(
  db: D1Database,
  userId: string,
  instanceId: string,
  previous: StoredPhoto | null,
): Promise<void> {
  if (!previous) {
    await db.prepare(
      'DELETE FROM user_backup_photos WHERE user_id = ? AND instance_id = ?',
    ).bind(userId, instanceId).run();
    return;
  }
  await db.prepare(
    `UPDATE user_backup_photos SET
       object_key = ?, size_bytes = ?, uploaded_at = ?, updated_at = ?,
       referenced_at = ?
     WHERE user_id = ? AND instance_id = ?`,
  ).bind(
    previous.objectKey,
    previous.sizeBytes,
    previous.uploadedAt,
    previous.updatedAt,
    previous.referencedAt,
    userId,
    instanceId,
  ).run();
}

export function backupPhotoReferenceStatements(
  db: D1Database,
  userId: string,
  instanceIds: string[],
  referencedAt: string,
): D1PreparedStatement[] {
  const statements: D1PreparedStatement[] = [
    db.prepare(
      'UPDATE user_backup_photos SET referenced_at = NULL WHERE user_id = ?',
    ).bind(userId),
  ];
  for (let offset = 0; offset < instanceIds.length; offset += 50) {
    const chunk = instanceIds.slice(offset, offset + 50);
    const placeholders = chunk.map(() => '?').join(', ');
    statements.push(
      db.prepare(
        `UPDATE user_backup_photos SET referenced_at = ?
         WHERE user_id = ? AND instance_id IN (${placeholders})`,
      ).bind(referencedAt, userId, ...chunk),
    );
  }
  return statements;
}

async function deletePhotoRows(
  db: D1Database,
  photos: StoredPhoto[],
): Promise<void> {
  if (photos.length === 0) return;
  await db.batch(photos.map((photo) => db.prepare(
    'DELETE FROM user_backup_photos WHERE user_id = ? AND instance_id = ?',
  ).bind(photo.userId, photo.instanceId)));
}

export async function cleanupUnreferencedPhotos(
  db: D1Database,
  bucket: R2Bucket,
  options: { userId?: string; olderThan?: Date } = {},
): Promise<number> {
  const clauses = ['referenced_at IS NULL'];
  const bindings: string[] = [];
  if (options.userId) {
    clauses.push('user_id = ?');
    bindings.push(options.userId);
  }
  if (options.olderThan) {
    clauses.push('updated_at < ?');
    bindings.push(options.olderThan.toISOString());
  }
  const result = await db.prepare(
    `SELECT user_id, instance_id, object_key, size_bytes,
            uploaded_at, updated_at, referenced_at
     FROM user_backup_photos
     WHERE ${clauses.join(' AND ')}
     ORDER BY updated_at
     LIMIT 500`,
  ).bind(...bindings).all<Record<string, unknown>>();
  const photos = result.results.map(storedPhotoFromRow);
  if (photos.length === 0) return 0;
  await bucket.delete(photos.map((photo) => photo.objectKey));
  await deletePhotoRows(db, photos);
  return photos.length;
}

export async function cleanupStalePhotoUploads(
  db: D1Database,
  bucket: R2Bucket,
): Promise<void> {
  const cutoff = new Date(Date.now() - staleUploadAgeMs);
  while (await cleanupUnreferencedPhotos(db, bucket, { olderThan: cutoff }) === 500) {
    // Drain at most one D1 page at a time without loading all object keys.
  }
}

export async function deleteUserPhotoRecords(
  db: D1Database,
  userId: string,
): Promise<void> {
  await db.prepare('DELETE FROM user_backup_photos WHERE user_id = ?')
    .bind(userId)
    .run();
}

export async function deleteUserPhotoObjects(
  bucket: R2Bucket,
  userId: string,
): Promise<void> {
  let cursor: string | undefined;
  do {
    const page = await bucket.list({ prefix: `users/${userId}/`, cursor });
    if (page.objects.length > 0) {
      await bucket.delete(page.objects.map((object) => object.key));
    }
    cursor = page.truncated ? page.cursor : undefined;
  } while (cursor);
}
