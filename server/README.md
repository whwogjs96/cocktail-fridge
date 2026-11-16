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

## Feedback (문의하기)

앱 설정 > 문의하기가 `POST /feedback` 으로 보내고, 관리자는
`GET /admin/feedback` 에서 읽는다.

- 쓰기: 로그인이 없으므로 기기별 하루 5건, 본문 2000자로 막는다.
  `deviceId` 는 앱이 만든 난수이며 사람을 식별하지 않는다.
- 읽기: Cloudflare Access 로 보호한다. 관리자 조회 결과에는 `device_id`
  를 포함하지 않는다.

### Cloudflare Access 설정 (최초 1회)

1. Cloudflare 대시보드 > Zero Trust > Access > Applications 에서 이 Worker
   의 `/admin/*` 경로를 보호하는 Self-hosted 애플리케이션을 만든다.
2. 본인 이메일만 허용하는 정책을 추가한다.
3. 애플리케이션의 **AUD 태그**와 **팀 도메인**을 Worker 변수로 넣는다.

```sh
npx wrangler secret put POLICY_AUD    # Access 애플리케이션의 AUD 태그
npx wrangler secret put TEAM_DOMAIN   # https://<팀이름>.cloudflareaccess.com
```

두 값이 모두 없으면 `/admin/feedback` 은 아무도 열 수 없다. 설정을 잊은
채 배포했을 때 문의함이 열려 있는 것이 가장 위험하므로 일부러 그렇게 했다.

Worker 는 Access 가 붙인 `cf-access-jwt-assertion` 토큰의 서명·발급자·
대상을 직접 검증한다. 헤더 존재만 확인하면 workers.dev 주소로 직접 들어와
헤더를 지어내는 요청을 막지 못한다.

로컬 개발에서는 `server/.dev.vars` 에 같은 이름으로 넣는다. 이 파일은
`.gitignore` 에 있어 커밋되지 않는다.

## Recipe tips (훈수두기)

앱 설정 > 훈수두기가 `POST /recipe-tips` 로 보내고, 관리자는
`GET /admin/tips` 에서 읽는다. 문의함과 같은 Access 보호를 쓴다.

- 어떤 레시피 이야기인지 `recipeId` + `recipeName` 으로 함께 받는다.
  둘 다 비어 있으면 새 레시피 추가 요청이다.
- 앱 내장 레시피와 서버 레시피가 따로 있으므로 `recipe_id` 에 외래키를
  걸지 않는다. 이름을 함께 받는 것도 서버가 id 만으로는 앱 내장 레시피를
  알 수 없기 때문이다.
- `creditName` 은 선택이다. 반영될 때 이름을 남기고 싶은 사람만 적는다.
- 하루 한도는 기기당 10건으로 문의(5건)보다 넉넉하다. 레시피를 고치자는
  이야기는 문의보다 자주 나온다.

## Future catalog updates

Upload only additional recipes and required ingredient definitions. Update all child tables and `meta.data_version` together in one transaction, increasing the version only when the catalog is ready. Preserve existing remote recipes: the client replaces its previous remote catalog with the complete new payload. Use recipe IDs distinct from bundled recipes, because bundled IDs take precedence. Remote images must use HTTPS URLs accessible to the app or assets already bundled in the released app.

Do not run `db:seed:remote` against production. `seed/seed.sql` is an old development catalog, clears catalog tables and contains bundled recipes. Keep production at version 0 until the first remote additions are ready.
