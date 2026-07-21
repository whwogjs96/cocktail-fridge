import { Hono } from 'hono';
import { cors } from 'hono/cors';
import { buildCatalog, readDataVersion } from './catalog';

export interface Env {
  DB: D1Database;
}

const app = new Hono<{ Bindings: Env }>();

app.use('*', cors());

app.get('/', (c) => c.json({ ok: true, service: 'cocktail-fridge-api' }));

/// Lightweight poll: the app calls this on every launch and only pulls the full
/// catalog when the returned version is higher than what it has stored locally.
app.get('/version', async (c) => {
  const version = await readDataVersion(c.env.DB);
  return c.json({ version });
});

/// Full master data. The app replaces its local recipes/ingredients with this
/// payload when the version advanced.
app.get('/catalog', async (c) => {
  const catalog = await buildCatalog(c.env.DB);
  return c.json(catalog);
});

export default app;
