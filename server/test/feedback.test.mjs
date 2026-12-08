/// 문의 기능의 검증·차단·이스케이프를 확인한다.
/// 실행: npm run test
import assert from 'node:assert/strict';
import { test } from 'node:test';

import {
  deleteExpiredFeedback,
  escapeHtml,
  isOverDailyLimit,
  validateFeedback,
} from '../src/feedback.ts';
import { renderFeedbackPage } from '../src/feedback_page.ts';
import { renderPrivacyPolicyPage } from '../src/privacy_page.ts';

test('빈 문의는 받지 않는다', () => {
  assert.equal(validateFeedback({ message: '   ', deviceId: 'd' }).error,
    'message_required');
});

test('너무 긴 문의는 받지 않는다', () => {
  assert.equal(
    validateFeedback({ message: 'a'.repeat(2001), deviceId: 'd' }).error,
    'message_too_long');
});

test('기기 ID 없이는 받지 않는다', () => {
  // 기기 ID가 없으면 도배 횟수를 셀 수 없다.
  assert.equal(validateFeedback({ message: '안녕' }).error, 'device_required');
});

test('이메일은 선택이지만 형태는 맞아야 한다', () => {
  assert.equal(
    validateFeedback({ message: '안녕', deviceId: 'd', email: 'nope' }).error,
    'email_invalid');

  // 비워두면 답장을 원하지 않는 것으로 본다.
  const blank = validateFeedback({ message: '안녕', deviceId: 'd', email: '  ' });
  assert.equal(blank.ok, true);
  assert.equal(blank.value.email, null);
});

test('정상 입력은 공백을 다듬어 통과시킨다', () => {
  const result = validateFeedback({
    message: '  건의할 게 있어요  ', deviceId: 'd', email: 'a@b.co',
  });
  assert.equal(result.ok, true);
  assert.equal(result.value.message, '건의할 게 있어요');
  assert.equal(result.value.email, 'a@b.co');
});

test('하루 한도를 넘으면 막는다', () => {
  assert.equal(isOverDailyLimit(4), false);
  assert.equal(isOverDailyLimit(5), true);
});

test('문의 본문과 이메일은 HTML 로 실행되지 않는다', () => {
  // 문의는 사용자가 쓴 값이다. 그대로 그리면 관리자 브라우저에서 실행된다.
  const page = renderFeedbackPage([{
    id: 1,
    message: '<script>alert(1)</script>',
    email: '"><img src=x onerror=alert(1)>',
    app_version: null, platform: null, created_at: 'd', handled: 0,
  }]);
  const item = page.slice(page.indexOf('<div class="item">'));

  assert.ok(!/<script/i.test(item), '본문이 script 태그로 살아났다');
  assert.ok(!/<img/i.test(item), '이메일이 img 태그로 살아났다');
  assert.ok(item.includes('&lt;script&gt;'));
  assert.ok(item.includes('&quot;&gt;&lt;img'));
});

test('escapeHtml 은 다섯 문자를 모두 바꾼다', () => {
  assert.equal(escapeHtml(`<>&"'`), '&lt;&gt;&amp;&quot;&#39;');
});

test('문의가 없으면 빈 안내를 보여준다', () => {
  assert.ok(renderFeedbackPage([]).includes('아직 들어온 문의가 없어요'));
});

test('1년이 지난 문의만 삭제한다', async () => {
  let query = '';
  const db = {
    prepare(sql) {
      query = sql;
      return { run: async () => undefined };
    },
  };

  await deleteExpiredFeedback(db);

  assert.match(query, /DELETE FROM feedback/);
  assert.match(query, /datetime\('now', '-1 year'\)/);
});

test('개인정보처리방침에 운영자와 실제 보관기간을 공개한다', () => {
  const page = renderPrivacyPolicyPage();
  assert.ok(page.includes('조재헌'));
  assert.ok(page.includes('niakaCho96@gmail.com'));
  assert.ok(page.includes('접수일로부터 1년'));
  assert.ok(page.includes('Cloudflare, Inc.'));
});
