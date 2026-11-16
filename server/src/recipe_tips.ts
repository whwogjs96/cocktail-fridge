/// 레시피 훈수 저장과 관리자 조회.
///
/// 문의(feedback)와 구조는 같지만 받는 항목이 다르다. 어떤 레시피에 대한
/// 이야기인지, 반영될 때 누구 이름으로 올릴지를 함께 받는다.

/// 한 기기가 하루에 보낼 수 있는 훈수 수. 문의와 따로 센다.
const DAILY_LIMIT = 10;

const MAX_MESSAGE_LENGTH = 2000;
const MAX_NAME_LENGTH = 40;
const MAX_RECIPE_ID_LENGTH = 100;
const MAX_RECIPE_NAME_LENGTH = 100;
const MAX_META_LENGTH = 50;

export interface RecipeTipInput {
  message: unknown;
  recipeId?: unknown;
  recipeName?: unknown;
  creditName?: unknown;
  deviceId?: unknown;
  appVersion?: unknown;
  platform?: unknown;
}

export type TipValidationError =
  | 'message_required'
  | 'message_too_long'
  | 'device_required';

export interface ValidRecipeTip {
  message: string;
  recipeId: string | null;
  recipeName: string | null;
  creditName: string | null;
  deviceId: string;
  appVersion: string | null;
  platform: string | null;
}

function trimmedString(value: unknown, max: number): string | null {
  if (typeof value !== 'string') return null;
  const trimmed = value.trim();
  if (trimmed.length === 0) return null;
  return trimmed.slice(0, max);
}

export function validateRecipeTip(
  input: RecipeTipInput,
):
  | { ok: true; value: ValidRecipeTip }
  | { ok: false; error: TipValidationError } {
  const message = typeof input.message === 'string' ? input.message.trim() : '';
  if (message.length === 0) return { ok: false, error: 'message_required' };
  if (message.length > MAX_MESSAGE_LENGTH) {
    return { ok: false, error: 'message_too_long' };
  }

  const deviceId = trimmedString(input.deviceId, 100);
  if (deviceId === null) return { ok: false, error: 'device_required' };

  // 레시피를 지목하지 않으면(새 레시피 요청) 둘 다 비어 있다.
  return {
    ok: true,
    value: {
      message,
      recipeId: trimmedString(input.recipeId, MAX_RECIPE_ID_LENGTH),
      recipeName: trimmedString(input.recipeName, MAX_RECIPE_NAME_LENGTH),
      creditName: trimmedString(input.creditName, MAX_NAME_LENGTH),
      deviceId,
      appVersion: trimmedString(input.appVersion, MAX_META_LENGTH),
      platform: trimmedString(input.platform, MAX_META_LENGTH),
    },
  };
}

export async function countRecentTipsForDevice(
  db: D1Database,
  deviceId: string,
): Promise<number> {
  const row = await db
    .prepare(
      `SELECT COUNT(*) AS count FROM recipe_tips
       WHERE device_id = ? AND created_at > datetime('now', '-1 day')`,
    )
    .bind(deviceId)
    .first<{ count: number }>();
  return row?.count ?? 0;
}

export function isOverTipDailyLimit(count: number): boolean {
  return count >= DAILY_LIMIT;
}

export async function insertRecipeTip(
  db: D1Database,
  tip: ValidRecipeTip,
): Promise<void> {
  await db
    .prepare(
      `INSERT INTO recipe_tips
         (recipe_id, recipe_name, message, credit_name, device_id,
          app_version, platform)
       VALUES (?, ?, ?, ?, ?, ?, ?)`,
    )
    .bind(
      tip.recipeId,
      tip.recipeName,
      tip.message,
      tip.creditName,
      tip.deviceId,
      tip.appVersion,
      tip.platform,
    )
    .run();
}

export interface RecipeTipRow {
  id: number;
  recipe_id: string | null;
  recipe_name: string | null;
  message: string;
  credit_name: string | null;
  app_version: string | null;
  platform: string | null;
  created_at: string;
  handled: number;
}

/// 관리자 목록. device_id 는 도배 차단 용도일 뿐이므로 조회에서 뺀다.
export async function listRecipeTips(
  db: D1Database,
  limit = 100,
): Promise<RecipeTipRow[]> {
  const result = await db
    .prepare(
      `SELECT id, recipe_id, recipe_name, message, credit_name,
              app_version, platform, created_at, handled
       FROM recipe_tips ORDER BY created_at DESC LIMIT ?`,
    )
    .bind(Math.min(Math.max(limit, 1), 500))
    .all<RecipeTipRow>();
  return result.results ?? [];
}
