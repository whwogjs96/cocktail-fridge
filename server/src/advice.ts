/// 레시피 오류 제보와 새 레시피 요청 저장·조회.

const DAILY_LIMIT = 5;
const MAX_MESSAGE_LENGTH = 2000;
const MAX_EMAIL_LENGTH = 254;
const MAX_RECIPE_ID_LENGTH = 100;
const MAX_RECIPE_NAME_LENGTH = 200;
const MAX_META_LENGTH = 50;

export type AdviceKind = 'recipe' | 'recipe_request';

export interface AdviceInput {
  kind?: unknown;
  recipeId?: unknown;
  recipeName?: unknown;
  message?: unknown;
  email?: unknown;
  deviceId?: unknown;
  appVersion?: unknown;
  platform?: unknown;
}

export type AdviceValidationError =
  | 'kind_invalid'
  | 'target_required'
  | 'message_required'
  | 'message_too_long'
  | 'email_invalid'
  | 'device_required';

export interface ValidAdvice {
  kind: AdviceKind;
  recipeId: string | null;
  recipeName: string;
  message: string;
  email: string | null;
  deviceId: string;
  appVersion: string | null;
  platform: string | null;
}

const EMAIL_PATTERN = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

function trimmedString(value: unknown, max: number): string | null {
  if (typeof value !== 'string') return null;
  const trimmed = value.trim();
  if (trimmed.length === 0) return null;
  return trimmed.slice(0, max);
}

export function validateAdvice(
  input: AdviceInput,
): { ok: true; value: ValidAdvice } | { ok: false; error: AdviceValidationError } {
  if (input.kind !== 'recipe' && input.kind !== 'recipe_request') {
    return { ok: false, error: 'kind_invalid' };
  }

  const recipeName = trimmedString(input.recipeName, MAX_RECIPE_NAME_LENGTH);
  const recipeId = trimmedString(input.recipeId, MAX_RECIPE_ID_LENGTH);
  if (recipeName === null || (input.kind === 'recipe' && recipeId === null)) {
    return { ok: false, error: 'target_required' };
  }

  const message = typeof input.message === 'string' ? input.message.trim() : '';
  if (message.length === 0) return { ok: false, error: 'message_required' };
  if (message.length > MAX_MESSAGE_LENGTH) {
    return { ok: false, error: 'message_too_long' };
  }

  const deviceId = trimmedString(input.deviceId, 100);
  if (deviceId === null) return { ok: false, error: 'device_required' };

  const rawEmail = typeof input.email === 'string' ? input.email.trim() : '';
  let email: string | null = null;
  if (rawEmail.length > 0) {
    if (rawEmail.length > MAX_EMAIL_LENGTH || !EMAIL_PATTERN.test(rawEmail)) {
      return { ok: false, error: 'email_invalid' };
    }
    email = rawEmail;
  }

  return {
    ok: true,
    value: {
      kind: input.kind,
      recipeId: input.kind === 'recipe' ? recipeId : null,
      recipeName,
      message,
      email,
      deviceId,
      appVersion: trimmedString(input.appVersion, MAX_META_LENGTH),
      platform: trimmedString(input.platform, MAX_META_LENGTH),
    },
  };
}

export async function countRecentAdviceForDevice(
  db: D1Database,
  deviceId: string,
): Promise<number> {
  const row = await db
    .prepare(
      `SELECT COUNT(*) AS count FROM advice
       WHERE device_id = ? AND created_at > datetime('now', '-1 day')`,
    )
    .bind(deviceId)
    .first<{ count: number }>();
  return row?.count ?? 0;
}

export function isOverAdviceDailyLimit(count: number): boolean {
  return count >= DAILY_LIMIT;
}

export async function insertAdvice(
  db: D1Database,
  advice: ValidAdvice,
): Promise<void> {
  await db
    .prepare(
      `INSERT INTO advice
       (kind, recipe_id, recipe_name, message, email, device_id, app_version, platform)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?)`,
    )
    .bind(
      advice.kind,
      advice.recipeId,
      advice.recipeName,
      advice.message,
      advice.email,
      advice.deviceId,
      advice.appVersion,
      advice.platform,
    )
    .run();
}

/// 보관기간이 지난 훈수를 예약 작업에서 영구 삭제한다.
export async function deleteExpiredAdvice(db: D1Database): Promise<void> {
  await db
    .prepare(
      `DELETE FROM advice
       WHERE created_at < datetime('now', '-1 year')`,
    )
    .run();
}

export interface AdviceRow {
  id: number;
  kind: AdviceKind;
  recipe_id: string | null;
  recipe_name: string;
  message: string;
  email: string | null;
  app_version: string | null;
  platform: string | null;
  created_at: string;
  handled: number;
}

export async function listAdvice(
  db: D1Database,
  limit = 100,
): Promise<AdviceRow[]> {
  const result = await db
    .prepare(
      `SELECT id, kind, recipe_id, recipe_name, message, email,
              app_version, platform, created_at, handled
       FROM advice ORDER BY created_at DESC LIMIT ?`,
    )
    .bind(Math.min(Math.max(limit, 1), 500))
    .all<AdviceRow>();
  return result.results ?? [];
}
