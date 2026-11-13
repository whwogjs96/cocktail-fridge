/// 사용자 문의 저장과 관리자 조회.
///
/// 카탈로그와 달리 이 데이터는 앱이 쓰고 관리자만 읽는다. 로그인이 없으므로
/// 쓰기는 기기별 횟수 제한으로, 읽기는 관리자 키로 막는다.

/// 한 기기가 하루에 보낼 수 있는 문의 수.
const DAILY_LIMIT = 5;

/// 본문 길이 제한. 너무 길면 저장 비용과 도배 피해가 커진다.
const MAX_MESSAGE_LENGTH = 2000;
const MAX_EMAIL_LENGTH = 254;
const MAX_META_LENGTH = 50;

export interface FeedbackInput {
  message: unknown;
  email?: unknown;
  deviceId?: unknown;
  appVersion?: unknown;
  platform?: unknown;
}

export type ValidationError =
  | 'message_required'
  | 'message_too_long'
  | 'email_invalid'
  | 'device_required';

export interface ValidFeedback {
  message: string;
  email: string | null;
  deviceId: string;
  appVersion: string | null;
  platform: string | null;
}

/// 이메일은 선택이지만, 적었다면 최소한 형태는 맞아야 한다. 오타가 있으면
/// 답장을 보낼 수 없는데 사용자는 보냈다고 생각하게 된다.
const EMAIL_PATTERN = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

function trimmedString(value: unknown, max: number): string | null {
  if (typeof value !== 'string') return null;
  const trimmed = value.trim();
  if (trimmed.length === 0) return null;
  return trimmed.slice(0, max);
}

export function validateFeedback(
  input: FeedbackInput,
): { ok: true; value: ValidFeedback } | { ok: false; error: ValidationError } {
  const message = typeof input.message === 'string' ? input.message.trim() : '';
  if (message.length === 0) return { ok: false, error: 'message_required' };
  if (message.length > MAX_MESSAGE_LENGTH) {
    return { ok: false, error: 'message_too_long' };
  }

  const deviceId = trimmedString(input.deviceId, 100);
  if (deviceId === null) return { ok: false, error: 'device_required' };

  // 빈 문자열은 "적지 않음"으로 본다. 적었다면 형태를 확인한다.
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
      message,
      email,
      deviceId,
      appVersion: trimmedString(input.appVersion, MAX_META_LENGTH),
      platform: trimmedString(input.platform, MAX_META_LENGTH),
    },
  };
}

/// 지난 24시간 동안 이 기기가 보낸 문의 수를 센다.
export async function countRecentForDevice(
  db: D1Database,
  deviceId: string,
): Promise<number> {
  const row = await db
    .prepare(
      `SELECT COUNT(*) AS count FROM feedback
       WHERE device_id = ? AND created_at > datetime('now', '-1 day')`,
    )
    .bind(deviceId)
    .first<{ count: number }>();
  return row?.count ?? 0;
}

export function isOverDailyLimit(count: number): boolean {
  return count >= DAILY_LIMIT;
}

export async function insertFeedback(
  db: D1Database,
  feedback: ValidFeedback,
): Promise<void> {
  await db
    .prepare(
      `INSERT INTO feedback (message, email, device_id, app_version, platform)
       VALUES (?, ?, ?, ?, ?)`,
    )
    .bind(
      feedback.message,
      feedback.email,
      feedback.deviceId,
      feedback.appVersion,
      feedback.platform,
    )
    .run();
}

export interface FeedbackRow {
  id: number;
  message: string;
  email: string | null;
  app_version: string | null;
  platform: string | null;
  created_at: string;
  handled: number;
}

/// 관리자 목록. device_id 는 도배 차단 용도일 뿐 읽을 이유가 없으므로
/// 조회에서 아예 빼둔다.
export async function listFeedback(
  db: D1Database,
  limit = 100,
): Promise<FeedbackRow[]> {
  const result = await db
    .prepare(
      `SELECT id, message, email, app_version, platform, created_at, handled
       FROM feedback ORDER BY created_at DESC LIMIT ?`,
    )
    .bind(Math.min(Math.max(limit, 1), 500))
    .all<FeedbackRow>();
  return result.results ?? [];
}

/// 관리자 키 비교. 길이가 다르면 바로 실패시키되, 같은 길이일 때는 모든
/// 문자를 끝까지 본다. 앞 글자부터 하나씩 맞춰보는 공격을 막기 위해서다.
export function isValidAdminKey(
  provided: string | null | undefined,
  expected: string | undefined,
): boolean {
  if (!expected || !provided) return false;
  if (provided.length !== expected.length) return false;
  let diff = 0;
  for (let i = 0; i < provided.length; i += 1) {
    diff |= provided.charCodeAt(i) ^ expected.charCodeAt(i);
  }
  return diff === 0;
}

/// 문의 본문은 사용자가 쓴 값이므로 그대로 HTML에 넣으면 스크립트가 섞여
/// 들어온다. 관리자 페이지에 그리기 전에 반드시 통과시킨다.
export function escapeHtml(value: string): string {
  return value
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;');
}
