-- 사용자 문의. 카탈로그와 달리 앱이 쓰고 관리자만 읽는다.
--
-- 이메일은 선택이다. 답장이 필요한 사람만 적게 하고, 비워두면 NULL로 둔다.
-- device_id 는 앱이 만든 임의의 익명 식별자이며 도배를 막는 용도로만 쓴다.
-- 사람을 식별하지 않으므로 기기를 지우거나 앱을 재설치하면 새로 발급된다.

CREATE TABLE IF NOT EXISTS feedback (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  message TEXT NOT NULL,
  email TEXT,
  device_id TEXT NOT NULL,
  app_version TEXT,
  platform TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  handled INTEGER NOT NULL DEFAULT 0
);

-- 관리자 목록은 항상 최신순으로 본다.
CREATE INDEX IF NOT EXISTS idx_feedback_created_at
  ON feedback (created_at DESC);

-- 하루 전송 횟수를 셀 때 쓴다.
CREATE INDEX IF NOT EXISTS idx_feedback_device_created
  ON feedback (device_id, created_at);
