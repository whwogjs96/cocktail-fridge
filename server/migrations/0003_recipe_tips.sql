-- 레시피 훈수. 문의와 달리 어떤 레시피에 대한 이야기인지, 그리고 반영될 때
-- 누구 이름으로 올릴지를 함께 받는다.
--
-- recipe_id 는 앱이 보낸 레시피 식별자다. 새 레시피를 요청하는 경우에는
-- 비어 있다. 앱 내장 레시피와 서버 레시피가 따로 있으므로 외래키를 걸지
-- 않는다. 앱에만 있는 레시피를 지목해도 받을 수 있어야 한다.
--
-- credit_name 은 선택이다. 반영될 때 이름을 남기고 싶은 사람만 적는다.

CREATE TABLE IF NOT EXISTS recipe_tips (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  recipe_id TEXT,
  recipe_name TEXT,
  message TEXT NOT NULL,
  credit_name TEXT,
  device_id TEXT NOT NULL,
  app_version TEXT,
  platform TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  handled INTEGER NOT NULL DEFAULT 0
);

-- 관리자 목록은 항상 최신순으로 본다.
CREATE INDEX IF NOT EXISTS idx_recipe_tips_created_at
  ON recipe_tips (created_at DESC);

-- 하루 전송 횟수를 셀 때 쓴다.
CREATE INDEX IF NOT EXISTS idx_recipe_tips_device_created
  ON recipe_tips (device_id, created_at);

-- 한 레시피에 모인 훈수를 함께 보고 싶을 때 쓴다.
CREATE INDEX IF NOT EXISTS idx_recipe_tips_recipe
  ON recipe_tips (recipe_id);
