import { Hono } from 'hono';
import { cors } from 'hono/cors';
import {
  type AdviceInput,
  countRecentAdviceForDevice,
  deleteExpiredAdvice,
  insertAdvice,
  isOverAdviceDailyLimit,
  listAdvice,
  validateAdvice,
} from './advice';
import { renderAdvicePage } from './advice_page';
import { buildCatalog, readDataVersion } from './catalog';
import { verifyAccess } from './access';
import {
  type FeedbackInput,
  countRecentForDevice,
  deleteExpiredFeedback,
  insertFeedback,
  isOverDailyLimit,
  listFeedback,
  validateFeedback,
} from './feedback';
import { renderFeedbackPage } from './feedback_page';
import { renderPrivacyPolicyPage } from './privacy_page';
import {
  authenticateUser,
  createUserSession,
  deleteExpiredSessions,
  revokeSession,
  type SocialCredentialInput,
} from './user_auth';
import {
  allowedPhoto,
  backupPhotoReferenceStatements,
  cleanupStalePhotoUploads,
  cleanupUnreferencedPhotos,
  deleteUserPhotoRecords,
  deleteUserPhotoObjects,
  maxPhotoBytes,
  photoExtension,
  photoObjectKey,
  reservePhotoStorage,
  rollbackPhotoStorage,
  validateBackupPayload,
  validInstanceId,
  type BackupPayload,
} from './user_backup';

export interface Env {
  DB: D1Database;
  /// 문의 DB와 물리적으로 분리한 레시피 훈수 전용 D1.
  ADVICE_DB?: D1Database;
  /// 로그인 계정, 세션, 사용자 백업 전용 D1.
  USER_DB?: D1Database;
  /// 사용자가 등록한 술 사진 전용 비공개 R2 버킷.
  USER_PHOTOS?: R2Bucket;
  /// 쉼표로 구분한 Google OAuth client id 목록.
  GOOGLE_CLIENT_IDS?: string;
  /// 쉼표로 구분한 Apple client id(bundle id) 목록.
  APPLE_CLIENT_IDS?: string;
  /// Cloudflare Access 팀 도메인. 예: https://<팀이름>.cloudflareaccess.com
  TEAM_DOMAIN?: string;
  /// Access 애플리케이션의 AUD 태그.
  POLICY_AUD?: string;
}

const app = new Hono<{ Bindings: Env }>();

// HTML·JSON·인증 실패를 포함해 관리자 응답이 캐시에 남지 않게 한다.
app.use('/admin/*', async (c, next) => {
  c.header('cache-control', 'no-store, private');
  c.header('x-robots-tag', 'noindex, nofollow');
  await next();
});

app.use('*', cors());

app.use('/auth/*', async (c, next) => {
  c.header('cache-control', 'no-store, private');
  await next();
});

app.use('/me/*', async (c, next) => {
  c.header('cache-control', 'no-store, private');
  await next();
});

app.get('/', (c) => c.json({ ok: true, service: 'cocktail-fridge-api' }));

app.get('/privacy', (c) => c.html(renderPrivacyPolicyPage(), 200, {
  'cache-control': 'public, max-age=3600',
  'content-language': 'ko',
  'content-security-policy': "default-src 'none'; style-src 'unsafe-inline'; base-uri 'none'; form-action 'none'; frame-ancestors 'none'",
  'x-content-type-options': 'nosniff',
}));

/// Lightweight poll: the app calls this on every launch and only pulls the full
/// catalog when the returned version is higher than what it has stored locally.
app.get('/version', async (c) => {
  const version = await readDataVersion(c.env.DB);
  return c.json({ version });
});

/// Full master data. The app replaces its local recipes/ingredients with this
/// payload when the version advanced.
app.get('/catalog', async (c) => {
  const catalog = await buildCatalog(c.env.DB);
  return c.json(catalog);
});

app.post('/auth/session', async (c) => {
  let body: unknown;
  try {
    body = await c.req.json();
  } catch {
    return c.json({ error: 'invalid_json' }, 400);
  }

  try {
    const session = await createUserSession(
      c.env,
      (body ?? {}) as SocialCredentialInput,
    );
    return c.json(session, 201);
  } catch (error) {
    const code = error instanceof Error ? error.message : 'authentication_failed';
    const status = code === 'auth_unavailable' || code === 'auth_not_configured'
      ? 503
      : 401;
    return c.json({ error: code }, status);
  }
});

app.get('/me', async (c) => {
  const auth = await authenticateUser(c.req.header('authorization'), c.env);
  if (!auth.ok) return c.json({ error: auth.error }, auth.status);
  return c.json({
    user: {
      id: auth.user.id,
      email: auth.user.email,
      provider: auth.user.provider,
    },
  });
});

app.delete('/auth/session', async (c) => {
  const auth = await authenticateUser(c.req.header('authorization'), c.env);
  if (!auth.ok) return c.json({ error: auth.error }, auth.status);
  await revokeSession(c.env.USER_DB!, auth.user.tokenHash);
  return c.body(null, 204);
});

app.get('/me/backup', async (c) => {
  const auth = await authenticateUser(c.req.header('authorization'), c.env);
  if (!auth.ok) return c.json({ error: auth.error }, auth.status);
  const row = await c.env.USER_DB!.prepare(
    `SELECT payload_json, updated_at FROM user_backups WHERE user_id = ?`,
  ).bind(auth.user.id).first<{ payload_json: string; updated_at: string }>();
  if (!row) return c.json({ error: 'backup_not_found' }, 404);
  return c.json({ backup: JSON.parse(row.payload_json), updatedAt: row.updated_at });
});

app.put('/me/backup/photos/:instanceId', async (c) => {
  const auth = await authenticateUser(c.req.header('authorization'), c.env);
  if (!auth.ok) return c.json({ error: auth.error }, auth.status);
  const bucket = c.env.USER_PHOTOS;
  if (!bucket) return c.json({ error: 'photo_storage_unavailable' }, 503);

  const instanceId = c.req.param('instanceId');
  if (!validInstanceId(instanceId)) {
    return c.json({ error: 'invalid_photo' }, 400);
  }
  const contentLength = Number(c.req.header('content-length') ?? '0');
  if (contentLength > maxPhotoBytes) {
    return c.json({ error: 'invalid_photo' }, 413);
  }

  let bytes: ArrayBuffer;
  try {
    bytes = await c.req.arrayBuffer();
  } catch {
    return c.json({ error: 'invalid_photo' }, 400);
  }
  const contentType = c.req.header('content-type') ?? 'application/octet-stream';
  if (!allowedPhoto(contentType, bytes.byteLength)) {
    return c.json({ error: 'invalid_photo' }, 400);
  }

  const key = photoObjectKey(auth.user.id, instanceId);
  const now = new Date().toISOString();
  let previous;
  try {
    previous = await reservePhotoStorage(
      c.env.USER_DB!,
      auth.user.id,
      instanceId,
      key,
      bytes.byteLength,
      now,
    );
  } catch (error) {
    if (error instanceof Error && error.message === 'storage_limit_reached') {
      return c.json({ error: 'storage_limit_reached' }, 507);
    }
    throw error;
  }

  try {
    await bucket.put(key, bytes, {
      httpMetadata: { contentType },
      customMetadata: {
        extension: photoExtension(c.req.header('x-photo-extension'), contentType),
      },
    });
  } catch (error) {
    await rollbackPhotoStorage(
      c.env.USER_DB!,
      auth.user.id,
      instanceId,
      previous,
    );
    throw error;
  }
  return c.body(null, 204);
});

app.put('/me/backup', async (c) => {
  const auth = await authenticateUser(c.req.header('authorization'), c.env);
  if (!auth.ok) return c.json({ error: auth.error }, auth.status);
  const bucket = c.env.USER_PHOTOS;
  if (!bucket) return c.json({ error: 'photo_storage_unavailable' }, 503);

  let decoded: unknown;
  try {
    decoded = await c.req.json();
  } catch {
    return c.json({ error: 'invalid_backup' }, 400);
  }
  const validation = validateBackupPayload(decoded);
  if (!validation.ok) return c.json({ error: validation.error }, 400);

  const photoItems = validation.value.userIngredients.filter((item) => item.hasPhoto);
  if (photoItems.length > 200) {
    return c.json({ error: 'photo_limit_exceeded' }, 413);
  }
  for (const item of photoItems) {
    const object = await bucket.head(photoObjectKey(auth.user.id, item.instanceId));
    if (!object) return c.json({ error: 'invalid_photo' }, 400);
  }

  const now = new Date().toISOString();
  const backupStatement = c.env.USER_DB!.prepare(
    `INSERT INTO user_backups (
       user_id, schema_version, payload_json, created_at, updated_at
     ) VALUES (?, 1, ?, ?, ?)
     ON CONFLICT(user_id) DO UPDATE SET
       schema_version = excluded.schema_version,
       payload_json = excluded.payload_json,
       updated_at = excluded.updated_at`,
  ).bind(auth.user.id, JSON.stringify(validation.value), now, now);

  await c.env.USER_DB!.batch([
    backupStatement,
    ...backupPhotoReferenceStatements(
      c.env.USER_DB!,
      auth.user.id,
      photoItems.map((item) => item.instanceId),
      now,
    ),
  ]);

  c.executionCtx.waitUntil(
    cleanupUnreferencedPhotos(c.env.USER_DB!, bucket, { userId: auth.user.id })
      .then(() => undefined),
  );

  return c.json({ ok: true, updatedAt: now });
});

app.get('/me/backup/photos/:instanceId', async (c) => {
  const auth = await authenticateUser(c.req.header('authorization'), c.env);
  if (!auth.ok) return c.json({ error: auth.error }, auth.status);
  const bucket = c.env.USER_PHOTOS;
  if (!bucket) return c.json({ error: 'photo_storage_unavailable' }, 503);

  const instanceId = c.req.param('instanceId');
  const row = await c.env.USER_DB!.prepare(
    'SELECT payload_json FROM user_backups WHERE user_id = ?',
  ).bind(auth.user.id).first<{ payload_json: string }>();
  if (!row) return c.json({ error: 'photo_not_found' }, 404);
  const payload = validateBackupPayload(JSON.parse(row.payload_json));
  if (!payload.ok || !payload.value.userIngredients.some(
    (item) => item.instanceId === instanceId && item.hasPhoto,
  )) {
    return c.json({ error: 'photo_not_found' }, 404);
  }

  const object = await bucket.get(photoObjectKey(auth.user.id, instanceId));
  if (!object) return c.json({ error: 'photo_not_found' }, 404);
  const headers = new Headers();
  object.writeHttpMetadata(headers);
  headers.set('cache-control', 'no-store, private');
  headers.set('x-photo-extension', object.customMetadata?.extension ?? '.jpg');
  return new Response(object.body, { headers });
});

app.delete('/me/backup', async (c) => {
  const auth = await authenticateUser(c.req.header('authorization'), c.env);
  if (!auth.ok) return c.json({ error: auth.error }, auth.status);
  const bucket = c.env.USER_PHOTOS;
  if (!bucket) return c.json({ error: 'photo_storage_unavailable' }, 503);
  await deleteUserPhotoObjects(bucket, auth.user.id);
  await c.env.USER_DB!.batch([
    c.env.USER_DB!.prepare('DELETE FROM user_backups WHERE user_id = ?')
      .bind(auth.user.id),
    c.env.USER_DB!.prepare('DELETE FROM user_backup_photos WHERE user_id = ?')
      .bind(auth.user.id),
  ]);
  return c.body(null, 204);
});

app.delete('/me/account', async (c) => {
  const auth = await authenticateUser(c.req.header('authorization'), c.env);
  if (!auth.ok) return c.json({ error: auth.error }, auth.status);
  const bucket = c.env.USER_PHOTOS;
  if (!bucket) return c.json({ error: 'photo_storage_unavailable' }, 503);
  await deleteUserPhotoObjects(bucket, auth.user.id);
  await deleteUserPhotoRecords(c.env.USER_DB!, auth.user.id);
  await c.env.USER_DB!.batch([
    c.env.USER_DB!.prepare('DELETE FROM user_backups WHERE user_id = ?').bind(auth.user.id),
    c.env.USER_DB!.prepare('DELETE FROM user_sessions WHERE user_id = ?').bind(auth.user.id),
    c.env.USER_DB!.prepare('DELETE FROM user_identities WHERE user_id = ?').bind(auth.user.id),
    c.env.USER_DB!.prepare('DELETE FROM users WHERE id = ?').bind(auth.user.id),
  ]);
  return c.body(null, 204);
});

/// 앱에서 보낸 문의를 저장한다. 로그인이 없으므로 기기별 하루 횟수로 도배를
/// 막는다. 실패 사유는 앱이 사용자에게 알맞은 안내를 띄울 수 있도록
/// 코드로 돌려주되, 문의 본문은 어떤 경우에도 로그에 남기지 않는다.
app.post('/feedback', async (c) => {
  let body: unknown;
  try {
    body = await c.req.json();
  } catch {
    return c.json({ error: 'invalid_json' }, 400);
  }

  const result = validateFeedback((body ?? {}) as FeedbackInput);
  if (!result.ok) {
    return c.json({ error: result.error }, 400);
  }

  const recent = await countRecentForDevice(c.env.DB, result.value.deviceId);
  if (isOverDailyLimit(recent)) {
    return c.json({ error: 'rate_limited' }, 429);
  }

  await insertFeedback(c.env.DB, result.value);
  return c.json({ ok: true }, 201);
});

/// 레시피 수정 의견과 추가 요청은 문의와 분리된 D1에 저장한다.
app.post('/advice', async (c) => {
  const db = c.env.ADVICE_DB;
  if (db === undefined) {
    return c.json({ error: 'advice_unavailable' }, 503);
  }

  let body: unknown;
  try {
    body = await c.req.json();
  } catch {
    return c.json({ error: 'invalid_json' }, 400);
  }

  const result = validateAdvice((body ?? {}) as AdviceInput);
  if (!result.ok) {
    return c.json({ error: result.error }, 400);
  }

  const recent = await countRecentAdviceForDevice(db, result.value.deviceId);
  if (isOverAdviceDailyLimit(recent)) {
    return c.json({ error: 'rate_limited' }, 429);
  }

  await insertAdvice(db, result.value);
  return c.json({ ok: true }, 201);
});

/// 관리자 문의함. Cloudflare Access 로 로그인한 사람만 들어온다.
///
/// Access 가 앞에서 막아주지만, workers.dev 주소로 직접 들어오면 Access 를
/// 거치지 않으므로 여기서 토큰을 다시 검증한다.
app.get('/admin/feedback', async (c) => {
  const access = await verifyAccess(
    c.req.header('cf-access-jwt-assertion'),
    { teamDomain: c.env.TEAM_DOMAIN, policyAud: c.env.POLICY_AUD },
  );
  if (!access.ok) {
    // 왜 막혔는지는 알려주지 않는다. 설정 누락과 위조를 구분해 주면
    // 공격자에게 힌트가 된다.
    return c.text('Not found', 404);
  }

  const rows = await listFeedback(c.env.DB);

  if (c.req.query('format') === 'json') {
    return c.json({ items: rows });
  }

  return c.html(renderFeedbackPage(rows));
});

app.get('/admin/advice', async (c) => {
  const access = await verifyAccess(
    c.req.header('cf-access-jwt-assertion'),
    { teamDomain: c.env.TEAM_DOMAIN, policyAud: c.env.POLICY_AUD },
  );
  if (!access.ok) return c.text('Not found', 404);

  const db = c.env.ADVICE_DB;
  if (db === undefined) return c.text('Not found', 404);
  const rows = await listAdvice(db);

  if (c.req.query('format') === 'json') {
    return c.json({ items: rows });
  }

  return c.html(renderAdvicePage(rows));
});

const handler: ExportedHandler<Env> = {
  fetch: app.fetch,
  scheduled: (_controller, env, ctx) => {
    const jobs: Promise<void>[] = [deleteExpiredFeedback(env.DB)];
    if (env.ADVICE_DB !== undefined) {
      jobs.push(deleteExpiredAdvice(env.ADVICE_DB));
    }
    if (env.USER_DB !== undefined) {
      jobs.push(deleteExpiredSessions(env.USER_DB));
      if (env.USER_PHOTOS !== undefined) {
        jobs.push(cleanupStalePhotoUploads(env.USER_DB, env.USER_PHOTOS));
      }
    }
    ctx.waitUntil(Promise.all(jobs).then(() => undefined));
  },
};

export default handler;
