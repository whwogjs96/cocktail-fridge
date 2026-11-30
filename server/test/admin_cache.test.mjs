import assert from 'node:assert/strict';
import { test } from 'node:test';
import http from 'node:http';
import * as jose from 'jose';

import handler from '../src/index.ts';

function assertPrivate(response) {
  assert.equal(response.headers.get('cache-control'), 'no-store, private');
  assert.equal(response.headers.get('x-robots-tag'), 'noindex, nofollow');
}

const context = { waitUntil() {} };
const emptyDb = {
  prepare() {
    return { bind() { return { all: async () => ({ results: [] }) }; } };
  },
};

test('인증 실패와 존재하지 않는 관리자 경로도 캐시하지 않는다', async () => {
  for (const path of ['/admin/feedback', '/admin/feedback?format=json',
    '/admin/advice', '/admin/advice?format=json', '/admin/missing']) {
    const response = await handler.fetch(new Request(`https://example.test${path}`), {}, context);
    assert.equal(response.status, 404);
    assertPrivate(response);
  }
});

test('인증된 관리자 HTML·JSON과 DB 미설정 응답을 캐시하지 않는다', async () => {
  const { publicKey, privateKey } = await jose.generateKeyPair('RS256', { extractable: true });
  const jwk = { ...await jose.exportJWK(publicKey), kid: 'cache-test', alg: 'RS256' };
  const server = http.createServer((_req, res) => {
    res.writeHead(200, { 'content-type': 'application/json' });
    res.end(JSON.stringify({ keys: [jwk] }));
  });
  await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
  try {
    const teamDomain = `http://127.0.0.1:${server.address().port}`;
    const token = await new jose.SignJWT({ email: 'owner@example.test' })
      .setProtectedHeader({ alg: 'RS256', kid: 'cache-test' })
      .setIssuer(teamDomain).setAudience('cache-aud').setExpirationTime('1h').sign(privateKey);
    const env = { TEAM_DOMAIN: teamDomain, POLICY_AUD: 'cache-aud', DB: emptyDb, ADVICE_DB: emptyDb };
    const request = (path) => new Request(`https://example.test${path}`, {
      headers: { 'cf-access-jwt-assertion': token },
    });
    for (const path of ['/admin/feedback', '/admin/advice']) {
      for (const format of ['', '?format=json']) {
        const response = await handler.fetch(request(path + format), env, context);
        assert.equal(response.status, 200);
        assertPrivate(response);
        if (format) assert.deepEqual(await response.json(), { items: [] });
        else assert.match(response.headers.get('content-type'), /text\/html/);
      }
    }
    const response = await handler.fetch(request('/admin/advice'), { ...env, ADVICE_DB: undefined }, context);
    assert.equal(response.status, 404);
    assertPrivate(response);
  } finally {
    await new Promise((resolve) => server.close(resolve));
  }
});

test('공개 개인정보처리방침의 캐시 정책은 유지한다', async () => {
  const response = await handler.fetch(new Request('https://example.test/privacy'), {}, context);
  assert.equal(response.status, 200);
  assert.equal(response.headers.get('cache-control'), 'public, max-age=3600');
});
