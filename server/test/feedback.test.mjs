/// 문의 기능의 검증·차단·이스케이프를 확인한다.
/// 실행: npm run test
import assert from 'node:assert/strict';
import { test } from 'node:test';

import {
  escapeHtml,
  isOverDailyLimit,
  isValidAdminKey,
  validateFeedback,
} from '../src/feedback.ts';
import { renderFeedbackPage } from '../src/feedback_page.ts';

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

test('관리자 키가 맞을 때만 연다', () => {
  assert.equal(isValidAdminKey('secret', 'secret'), true);
  assert.equal(isValidAdminKey('secrex', 'secret'), false);
  assert.equal(isValidAdminKey('secre', 'secret'), false);
  assert.equal(isValidAdminKey('', 'secret'), false);
  assert.equal(isValidAdminKey(undefined, 'secret'), false);
});

test('ADMIN_KEY 를 설정하지 않으면 아무도 못 연다', () => {
  // 설정을 빠뜨렸을 때 문의함이 열린 채로 있으면 안 된다.
  assert.equal(isValidAdminKey('anything', undefined), false);
  assert.equal(isValidAdminKey('', ''), false);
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
