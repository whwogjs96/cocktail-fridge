/// 훈수 입력 검증과 관리자 페이지 이스케이프를 확인한다.
import assert from 'node:assert/strict';
import { test } from 'node:test';

import {
  deleteExpiredAdvice,
  isOverAdviceDailyLimit,
  validateAdvice,
} from '../src/advice.ts';
import { renderAdvicePage } from '../src/advice_page.ts';

test('기존 레시피 훈수는 레시피 ID와 이름이 모두 필요하다', () => {
  assert.equal(validateAdvice({
    kind: 'recipe', recipeName: '진 토닉', message: '라임 양 확인', deviceId: 'd',
  }).error, 'target_required');
});

test('레시피 추가 요청은 레시피 ID 없이 통과한다', () => {
  const result = validateAdvice({
    kind: 'recipe_request', recipeName: '레시피 추가 요청',
    message: '비즈 니즈를 추가해 주세요', deviceId: 'd',
  });
  assert.equal(result.ok, true);
  assert.equal(result.value.recipeId, null);
});

test('빈 내용과 잘못된 이메일은 받지 않는다', () => {
  assert.equal(validateAdvice({
    kind: 'recipe_request', recipeName: '추가', message: ' ', deviceId: 'd',
  }).error, 'message_required');
  assert.equal(validateAdvice({
    kind: 'recipe_request', recipeName: '추가', message: '내용',
    deviceId: 'd', email: 'broken',
  }).error, 'email_invalid');
});

test('훈수도 기기별 하루 5건으로 제한한다', () => {
  assert.equal(isOverAdviceDailyLimit(4), false);
  assert.equal(isOverAdviceDailyLimit(5), true);
});

test('훈수 대상과 본문은 관리자 HTML에서 실행되지 않는다', () => {
  const page = renderAdvicePage([{
    id: 1,
    kind: 'recipe',
    recipe_id: 'gin_tonic"><img src=x onerror=alert(1)>',
    recipe_name: '<script>alert(1)</script>',
    message: '<svg onload=alert(1)>',
    email: null,
    app_version: null,
    platform: null,
    created_at: 'd',
    handled: 0,
  }]);
  const item = page.slice(page.indexOf('<div class="item">'));

  assert.ok(!/<script/i.test(item));
  assert.ok(!/<img/i.test(item));
  assert.ok(!/<svg/i.test(item));
  assert.ok(item.includes('&lt;script&gt;'));
  assert.ok(item.includes('&lt;svg'));
});

test('훈수가 없으면 빈 안내를 보여준다', () => {
  assert.ok(renderAdvicePage([]).includes('아직 들어온 훈수가 없어요'));
});

test('1년이 지난 훈수만 삭제한다', async () => {
  let query = '';
  const db = {
    prepare(sql) {
      query = sql;
      return { run: async () => undefined };
    },
  };

  await deleteExpiredAdvice(db);

  assert.match(query, /DELETE FROM advice/);
  assert.match(query, /datetime\('now', '-1 year'\)/);
});
