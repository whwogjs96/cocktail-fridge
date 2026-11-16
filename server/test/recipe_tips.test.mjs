/// 레시피 훈수의 검증과 이스케이프.
import assert from 'node:assert/strict';
import { test } from 'node:test';

import {
  isOverTipDailyLimit,
  validateRecipeTip,
} from '../src/recipe_tips.ts';
import { renderRecipeTipsPage } from '../src/feedback_page.ts';

test('내용이 없으면 받지 않는다', () => {
  assert.equal(
    validateRecipeTip({ message: '   ', deviceId: 'd' }).error,
    'message_required');
});

test('너무 길면 받지 않는다', () => {
  assert.equal(
    validateRecipeTip({ message: 'a'.repeat(2001), deviceId: 'd' }).error,
    'message_too_long');
});

test('기기 ID 없이는 받지 않는다', () => {
  assert.equal(validateRecipeTip({ message: '훈수' }).error, 'device_required');
});

test('레시피를 지목하지 않아도 받는다', () => {
  // 새 레시피를 요청하는 경우다.
  const result = validateRecipeTip({ message: '모히토 추가해주세요', deviceId: 'd' });
  assert.equal(result.ok, true);
  assert.equal(result.value.recipeId, null);
  assert.equal(result.value.recipeName, null);
});

test('레시피와 이름을 함께 받는다', () => {
  const result = validateRecipeTip({
    message: '라임 양이 너무 많아요',
    recipeId: 'mojito',
    recipeName: '모히토',
    creditName: '홍길동',
    deviceId: 'd',
  });
  assert.equal(result.ok, true);
  assert.equal(result.value.recipeId, 'mojito');
  assert.equal(result.value.recipeName, '모히토');
  assert.equal(result.value.creditName, '홍길동');
});

test('이름을 비우면 저장하지 않는다', () => {
  const result = validateRecipeTip({
    message: '훈수', deviceId: 'd', creditName: '   ',
  });
  assert.equal(result.ok, true);
  assert.equal(result.value.creditName, null);
});

test('하루 한도는 문의보다 넉넉하다', () => {
  assert.equal(isOverTipDailyLimit(9), false);
  assert.equal(isOverTipDailyLimit(10), true);
});

test('레시피 이름과 제보자 이름도 HTML 로 실행되지 않는다', () => {
  // 본문뿐 아니라 이 두 칸도 사용자가 보낸 값이다.
  const page = renderRecipeTipsPage([{
    id: 1,
    recipe_id: 'x',
    recipe_name: '<script>alert(1)</script>',
    message: '<img src=x onerror=alert(2)>',
    credit_name: '"><b>bold</b>',
    app_version: null, platform: null, created_at: 'd', handled: 0,
  }]);
  const item = page.slice(page.indexOf('<div class="item">'));

  assert.ok(!/<script/i.test(item), '레시피 이름이 script 로 살아났다');
  assert.ok(!/<img/i.test(item), '본문이 img 로 살아났다');
  assert.ok(!/<b>/i.test(item), '제보자 이름이 태그로 살아났다');
});

test('레시피를 지목하지 않은 훈수는 새 레시피 요청으로 보여준다', () => {
  const page = renderRecipeTipsPage([{
    id: 1, recipe_id: null, recipe_name: null,
    message: '모히토 추가해주세요', credit_name: null,
    app_version: null, platform: null, created_at: 'd', handled: 0,
  }]);
  assert.ok(page.includes('새 레시피 요청'));
});

test('훈수가 없으면 빈 안내를 보여준다', () => {
  assert.ok(renderRecipeTipsPage([]).includes('아직 들어온 훈수가 없어요'));
});
