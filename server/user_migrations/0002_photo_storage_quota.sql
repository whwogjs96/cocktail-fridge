PRAGMA foreign_keys = ON;

-- 8 GiB hard stop leaves a margin below R2's 10 GB-month free allowance.
CREATE TABLE backup_storage_usage (
  singleton INTEGER PRIMARY KEY CHECK (singleton = 1),
  total_bytes INTEGER NOT NULL DEFAULT 0
    CHECK (total_bytes >= 0 AND total_bytes <= 8589934592)
);

INSERT INTO backup_storage_usage (singleton, total_bytes) VALUES (1, 0);

CREATE TABLE user_backup_photos (
  user_id TEXT NOT NULL,
  instance_id TEXT NOT NULL,
  object_key TEXT NOT NULL UNIQUE,
  size_bytes INTEGER NOT NULL CHECK (size_bytes > 0 AND size_bytes <= 10485760),
  uploaded_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  referenced_at TEXT,
  PRIMARY KEY (user_id, instance_id),
  FOREIGN KEY (user_id) REFERENCES users (id) ON DELETE CASCADE
);

CREATE INDEX user_backup_photos_reference_idx
  ON user_backup_photos (referenced_at, updated_at);

CREATE TRIGGER user_backup_photos_after_insert
AFTER INSERT ON user_backup_photos
BEGIN
  UPDATE backup_storage_usage
  SET total_bytes = total_bytes + NEW.size_bytes
  WHERE singleton = 1;
END;

CREATE TRIGGER user_backup_photos_after_size_update
AFTER UPDATE OF size_bytes ON user_backup_photos
BEGIN
  UPDATE backup_storage_usage
  SET total_bytes = total_bytes + NEW.size_bytes - OLD.size_bytes
  WHERE singleton = 1;
END;

CREATE TRIGGER user_backup_photos_after_delete
AFTER DELETE ON user_backup_photos
BEGIN
  UPDATE backup_storage_usage
  SET total_bytes = total_bytes - OLD.size_bytes
  WHERE singleton = 1;
END;
