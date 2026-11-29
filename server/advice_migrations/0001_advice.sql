-- 문의와 물리적으로 분리한 훈수 전용 D1 스키마.

CREATE TABLE IF NOT EXISTS advice (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  kind TEXT NOT NULL CHECK (kind IN ('recipe', 'recipe_request')),
  recipe_id TEXT,
  recipe_name TEXT NOT NULL,
  message TEXT NOT NULL,
  email TEXT,
  device_id TEXT NOT NULL,
  app_version TEXT,
  platform TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  handled INTEGER NOT NULL DEFAULT 0
);

CREATE INDEX IF NOT EXISTS idx_advice_created_at
  ON advice (created_at DESC);

CREATE INDEX IF NOT EXISTS idx_advice_device_created
  ON advice (device_id, created_at);
