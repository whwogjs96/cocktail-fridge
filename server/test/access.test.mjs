/// Cloudflare Access 토큰 검증.
///
/// Access 는 Worker 앞에 서서 로그인하지 않은 사람을 막아준다. 하지만
/// workers.dev 주소로 직접 들어오면 Access 를 거치지 않으므로, 헤더가
/// 있다는 것만으로 믿으면 아무나 지어낸 헤더로 문의함을 열 수 있다.
/// 그래서 서명까지 검증하는지 확인한다.
import assert from 'node:assert/strict';
import { test } from 'node:test';
import http from 'node:http';
import * as jose from 'jose';

import { verifyAccess } from '../src/access.ts';

const TEAM = 'https://example.cloudflareaccess.com';
const AUD = 'test-aud-tag';

test('설정이 없으면 아무도 들여보내지 않는다', async () => {
  // 설정을 잊은 채 배포했을 때 문의함이 열려 있는 것이 가장 위험하다.
  assert.equal(
    (await verifyAccess('whatever', {})).reason, 'not_configured');
  assert.equal(
    (await verifyAccess('whatever', { teamDomain: TEAM })).reason,
    'not_configured');
  assert.equal(
    (await verifyAccess('whatever', { policyAud: AUD })).reason,
    'not_configured');
});

test('토큰이 없으면 막는다', async () => {
  const result = await verifyAccess(null, { teamDomain: TEAM, policyAud: AUD });
  assert.equal(result.ok, false);
  assert.equal(result.reason, 'no_token');
});

test('아무 문자열이나 넣으면 막는다', async () => {
  const result = await verifyAccess('not-a-jwt',
    { teamDomain: TEAM, policyAud: AUD });
  assert.equal(result.ok, false);
  assert.equal(result.reason, 'invalid_token');
});

test('남의 키로 서명한 토큰은 막는다', async () => {
  // 형식은 완벽한 JWT 지만 Cloudflare 가 서명한 것이 아니다.
  const { privateKey } = await jose.generateKeyPair('RS256');
  const forged = await new jose.SignJWT({ email: 'attacker@example.com' })
    .setProtectedHeader({ alg: 'RS256' })
    .setIssuer(TEAM)
    .setAudience(AUD)
    .setExpirationTime('1h')
    .sign(privateKey);

  const result = await verifyAccess(forged,
    { teamDomain: TEAM, policyAud: AUD });
  assert.equal(result.ok, false, '위조 토큰이 통과했다');
  assert.equal(result.reason, 'invalid_token');
});

test('실패해도 토큰 내용을 밖으로 흘리지 않는다', async () => {
  const result = await verifyAccess('a.b.c',
    { teamDomain: TEAM, policyAud: AUD });
  // 돌려주는 값은 정해진 사유 코드뿐이다.
  assert.deepEqual(Object.keys(result).sort(), ['ok', 'reason']);
});

/// 아래 세 가지는 Cloudflare 의 인증서 엔드포인트를 흉내 내어, 진짜로
/// 서명된 토큰이 통과하는지까지 확인한다. 막기만 하고 통과시키지 못하면
/// 문의함을 본인도 못 여는 것이므로 정상 경로도 반드시 본다.
async function withFakeAccessServer(run) {
  const { publicKey, privateKey } = await jose.generateKeyPair('RS256', {
    extractable: true,
  });
  const jwk = await jose.exportJWK(publicKey);
  jwk.kid = 'test-key';
  jwk.alg = 'RS256';

  const server = http.createServer((req, res) => {
    if (req.url === '/cdn-cgi/access/certs') {
      res.writeHead(200, { 'content-type': 'application/json' });
      res.end(JSON.stringify({ keys: [jwk] }));
    } else {
      res.writeHead(404);
      res.end();
    }
  });
  await new Promise((resolve) => server.listen(0, resolve));
  const teamDomain = `http://127.0.0.1:${server.address().port}`;

  const sign = (claims, options = {}) =>
    new jose.SignJWT({ email: 'owner@example.com', ...claims })
      .setProtectedHeader({ alg: 'RS256', kid: 'test-key' })
      .setIssuer(teamDomain)
      .setAudience(options.audience ?? AUD)
      .setExpirationTime(options.expiresAt ?? '1h')
      .sign(privateKey);

  try {
    await run({ teamDomain, sign });
  } finally {
    server.close();
  }
}

test('올바르게 서명된 토큰은 통과하고 이메일을 읽는다', async () => {
  await withFakeAccessServer(async ({ teamDomain, sign }) => {
    const result = await verifyAccess(await sign({}), {
      teamDomain,
      policyAud: AUD,
    });
    assert.equal(result.ok, true);
    assert.equal(result.email, 'owner@example.com');
  });
});

test('만료된 토큰은 막는다', async () => {
  await withFakeAccessServer(async ({ teamDomain, sign }) => {
    const expired = await sign({}, {
      expiresAt: Math.floor(Date.now() / 1000) - 60,
    });
    const result = await verifyAccess(expired, {
      teamDomain,
      policyAud: AUD,
    });
    assert.equal(result.ok, false);
  });
});

test('다른 애플리케이션용 토큰은 막는다', async () => {
  // 같은 팀의 다른 Access 앱 토큰으로 문의함을 열 수 있으면 안 된다.
  await withFakeAccessServer(async ({ teamDomain, sign }) => {
    const other = await sign({}, { audience: 'some-other-app' });
    const result = await verifyAccess(other, {
      teamDomain,
      policyAud: AUD,
    });
    assert.equal(result.ok, false);
  });
});
