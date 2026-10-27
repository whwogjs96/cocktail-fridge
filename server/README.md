# Cocktail Fridge catalog API

Production: https://cocktail-fridge-api.whwogjs96.workers.dev

- Worker: `cocktail-fridge-api`
- D1: `cocktail-fridge` (APAC)
- Initial catalog version: `0`; no remote recipes or ingredients.
- App-bundled recipes remain local. Server catalog is for additional recipes.

## Verify

```sh
curl https://cocktail-fridge-api.whwogjs96.workers.dev/version
curl https://cocktail-fridge-api.whwogjs96.workers.dev/catalog
```

## Deploy

```sh
npm ci
npx tsc --noEmit
npx wrangler d1 migrations apply cocktail-fridge --remote
npm run deploy
```

## App connection

```sh
flutter build appbundle --dart-define=API_BASE_URL=https://cocktail-fridge-api.whwogjs96.workers.dev
```

Run the Flutter command from the repository root. Production API is the app default. Each app launch checks for a newer catalog in the background; Settings > Sync now also supports manual updates. Local recipes remain available while syncing and when offline.

## Future catalog updates

Upload only additional recipes and required ingredient definitions. Update all child tables and `meta.data_version` together in one transaction, increasing the version only when the catalog is ready. Preserve existing remote recipes: the client replaces its previous remote catalog with the complete new payload. Use recipe IDs distinct from bundled recipes, because bundled IDs take precedence. Remote images must use HTTPS URLs accessible to the app or assets already bundled in the released app.

Do not run `db:seed:remote` against production. `seed/seed.sql` is an old development catalog, clears catalog tables and contains bundled recipes. Keep production at version 0 until the first remote additions are ready.
