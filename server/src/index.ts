import { Hono } from 'hono';
import { cors } from 'hono/cors';
import { buildCatalog, readDataVersion } from './catalog';
import {
  type FeedbackInput,
  countRecentForDevice,
  insertFeedback,
  isOverDailyLimit,
  isValidAdminKey,
  listFeedback,
  validateFeedback,
} from './feedback';
import { renderFeedbackPage } from './feedback_page';

export interface Env {
  DB: D1Database;
  /// 관리자 문의함을 여는 키. `wrangler secret put ADMIN_KEY` 로 넣는다.
  ADMIN_KEY?: string;
}

const app = new Hono<{ Bindings: Env }>();

app.use('*', cors());

app.get('/', (c) => c.json({ ok: true, service: 'cocktail-fridge-api' }));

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

/// 관리자 문의함. 키는 헤더나 쿼리로 받는다. 쿼리는 브라우저 북마크용이다.
app.get('/admin/feedback', async (c) => {
  const key = c.req.header('x-admin-key') ?? c.req.query('key');
  if (!isValidAdminKey(key, c.env.ADMIN_KEY)) {
    // 키가 아예 설정되지 않은 경우와 틀린 경우를 구분해 알려주지 않는다.
    return c.text('Not found', 404);
  }

  const rows = await listFeedback(c.env.DB);

  if (c.req.query('format') === 'json') {
    return c.json({ items: rows });
  }

  return c.html(renderFeedbackPage(rows), 200, {
    // 문의 내용이 중간 캐시나 검색엔진에 남지 않게 한다.
    'cache-control': 'no-store, private',
    'x-robots-tag': 'noindex, nofollow',
  });
});

export default app;
