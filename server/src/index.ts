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

export interface Env {
  DB: D1Database;
  /// 문의 DB와 물리적으로 분리한 레시피 훈수 전용 D1.
  ADVICE_DB?: D1Database;
  /// Cloudflare Access 팀 도메인. 예: https://<팀이름>.cloudflareaccess.com
  TEAM_DOMAIN?: string;
  /// Access 애플리케이션의 AUD 태그.
  POLICY_AUD?: string;
}

const app = new Hono<{ Bindings: Env }>();

app.use('*', cors());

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

  return c.html(renderFeedbackPage(rows), 200, {
    // 문의 내용이 중간 캐시나 검색엔진에 남지 않게 한다.
    'cache-control': 'no-store, private',
    'x-robots-tag': 'noindex, nofollow',
  });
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

  return c.html(renderAdvicePage(rows), 200, {
    'cache-control': 'no-store, private',
    'x-robots-tag': 'noindex, nofollow',
  });
});

const handler: ExportedHandler<Env> = {
  fetch: app.fetch,
  scheduled: (_controller, env, ctx) => {
    const jobs: Promise<void>[] = [deleteExpiredFeedback(env.DB)];
    if (env.ADVICE_DB !== undefined) {
      jobs.push(deleteExpiredAdvice(env.ADVICE_DB));
    }
    ctx.waitUntil(Promise.all(jobs).then(() => undefined));
  },
};

export default handler;
