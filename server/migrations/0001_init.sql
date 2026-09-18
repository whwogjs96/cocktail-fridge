-- Master catalog schema for the cocktail-fridge API (D1 / SQLite).
-- Mirrors the app's local schema minus the user-only tables
-- (user_ingredients, favorites), which stay client-side until auth lands.

CREATE TABLE IF NOT EXISTS meta (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS ingredients (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  category TEXT NOT NULL,
  is_alcoholic INTEGER NOT NULL,
  aliases TEXT NOT NULL,
  purchase_priority INTEGER NOT NULL,
  parent_ingredient_id TEXT,
  substitute_ingredient_ids TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS recipes (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  description TEXT NOT NULL,
  image_asset_path TEXT NOT NULL,
  difficulty TEXT NOT NULL,
  alcohol_by_volume_min REAL NOT NULL,
  alcohol_by_volume_max REAL NOT NULL,
  base_ingredient_id TEXT NOT NULL,
  glass_type TEXT NOT NULL,
  method TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS recipe_ingredients (
  recipe_id TEXT NOT NULL,
  ingredient_id TEXT NOT NULL,
  amount_text TEXT NOT NULL,
  role TEXT NOT NULL,
  position INTEGER NOT NULL,
  PRIMARY KEY (recipe_id, ingredient_id, role),
  FOREIGN KEY (recipe_id) REFERENCES recipes (id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS recipe_steps (
  recipe_id TEXT NOT NULL,
  step_order INTEGER NOT NULL,
  text TEXT NOT NULL,
  PRIMARY KEY (recipe_id, step_order),
  FOREIGN KEY (recipe_id) REFERENCES recipes (id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS recipe_tags (
  recipe_id TEXT NOT NULL,
  tag TEXT NOT NULL,
  kind TEXT NOT NULL,
  position INTEGER NOT NULL,
  PRIMARY KEY (recipe_id, tag, kind),
  FOREIGN KEY (recipe_id) REFERENCES recipes (id) ON DELETE CASCADE
);
