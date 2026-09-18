/// D1 queries + serialization for the read-only catalog API.
///
/// The JSON shape mirrors the Flutter app's seed models so the client can map
/// it straight into its local SQLite tables:
///   ingredient: { id, name, category, isAlcoholic, aliases[], purchasePriority,
///                 parentIngredientId, substituteIngredientIds[] }
///   recipe:     { id, name, description, imageUrl, difficulty,
///                 alcoholByVolumeMin, alcoholByVolumeMax,
///                 baseIngredientId, glassType, method, ingredients[], steps[], tags[],
///                 flavorTags[], occasionTags[] }

interface IngredientRow {
  id: string;
  name: string;
  category: string;
  is_alcoholic: number;
  aliases: string;
  purchase_priority: number;
  parent_ingredient_id: string | null;
  substitute_ingredient_ids: string;
}

interface RecipeRow {
  id: string;
  name: string;
  description: string;
  image_asset_path: string;
  difficulty: string;
  alcohol_by_volume_min: number;
  alcohol_by_volume_max: number;
  base_ingredient_id: string;
  glass_type: string;
  method: string;
}

interface RecipeIngredientRow {
  recipe_id: string;
  ingredient_id: string;
  amount_text: string;
  role: string;
  position: number;
}

interface RecipeStepRow {
  recipe_id: string;
  step_order: number;
  text: string;
}

interface RecipeTagRow {
  recipe_id: string;
  tag: string;
  kind: string;
  position: number;
}

export async function readDataVersion(db: D1Database): Promise<number> {
  const row = await db
    .prepare("SELECT value FROM meta WHERE key = 'data_version'")
    .first<{ value: string }>();
  return row ? Number(row.value) : 0;
}

export async function buildCatalog(db: D1Database) {
  const [
    version,
    ingredients,
    recipes,
    recipeIngredients,
    recipeSteps,
    recipeTags,
  ] = await Promise.all([
    readDataVersion(db),
    db.prepare('SELECT * FROM ingredients ORDER BY purchase_priority DESC, id').all<IngredientRow>(),
    db.prepare('SELECT * FROM recipes ORDER BY id').all<RecipeRow>(),
    db.prepare('SELECT * FROM recipe_ingredients ORDER BY recipe_id, position').all<RecipeIngredientRow>(),
    db.prepare('SELECT * FROM recipe_steps ORDER BY recipe_id, step_order').all<RecipeStepRow>(),
    db.prepare('SELECT * FROM recipe_tags ORDER BY recipe_id, kind, position').all<RecipeTagRow>(),
  ]);

  // Index child rows by recipe for O(1) assembly.
  const ingredientsByRecipe = groupBy(recipeIngredients.results, (r) => r.recipe_id);
  const stepsByRecipe = groupBy(recipeSteps.results, (r) => r.recipe_id);
  const tagsByRecipe = groupBy(recipeTags.results, (r) => r.recipe_id);

  const serializedIngredients = ingredients.results.map((row) => ({
    id: row.id,
    name: row.name,
    category: row.category,
    isAlcoholic: row.is_alcoholic === 1,
    aliases: safeJsonArray(row.aliases),
    purchasePriority: row.purchase_priority,
    parentIngredientId: row.parent_ingredient_id,
    substituteIngredientIds: safeJsonArray(row.substitute_ingredient_ids),
  }));

  const serializedRecipes = recipes.results.map((row) => {
    const tagRows = tagsByRecipe.get(row.id) ?? [];
    return {
      id: row.id,
      name: row.name,
      description: row.description,
      imageUrl: row.image_asset_path,
      difficulty: row.difficulty,
      alcoholByVolumeMin: row.alcohol_by_volume_min,
      alcoholByVolumeMax: row.alcohol_by_volume_max,
      baseIngredientId: row.base_ingredient_id,
      glassType: row.glass_type,
      method: row.method,
      ingredients: (ingredientsByRecipe.get(row.id) ?? []).map((r) => ({
        ingredientId: r.ingredient_id,
        amountText: r.amount_text,
        role: r.role,
      })),
      steps: (stepsByRecipe.get(row.id) ?? []).map((r) => r.text),
      tags: tagRows.filter((t) => t.kind === 'tag').map((t) => t.tag),
      flavorTags: tagRows.filter((t) => t.kind === 'flavor').map((t) => t.tag),
      occasionTags: tagRows.filter((t) => t.kind === 'occasion').map((t) => t.tag),
    };
  });

  return {
    version,
    ingredients: serializedIngredients,
    recipes: serializedRecipes,
  };
}

function groupBy<T>(rows: T[], key: (row: T) => string): Map<string, T[]> {
  const map = new Map<string, T[]>();
  for (const row of rows) {
    const k = key(row);
    const bucket = map.get(k);
    if (bucket) bucket.push(row);
    else map.set(k, [row]);
  }
  return map;
}

function safeJsonArray(raw: string): string[] {
  try {
    const parsed = JSON.parse(raw);
    return Array.isArray(parsed) ? parsed : [];
  } catch {
    return [];
  }
}
