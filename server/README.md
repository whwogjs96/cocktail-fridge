# Cocktail Fridge catalog API

Production: https://cocktail-fridge-api.whwogjs96.workers.dev

- Worker: `cocktail-fridge-api`
- D1: `cocktail-fridge` (APAC)
- Advice D1: `cocktail-fridge-advice` (문의 DB와 분리)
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

문의와 훈수는 접수일로부터 1년간 보관한다. Worker의 예약 작업이 매일
03:00 KST에 실행되어 1년이 지난 레코드를 두 D1에서 삭제한다.

## Privacy policy

`GET /privacy`는 앱과 스토어 등록에서 함께 사용하는 공개 개인정보처리방침이다.
수집 항목, 보관기간, 운영자 또는 Cloudflare 구성이 바뀌면 실제 코드와 이 문서를
같은 배포에서 수정해야 한다.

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

## Advice (훈수두기)

앱 설정 > 훈수두기가 `POST /advice`로 보내고, 관리자는
`GET /admin/advice`에서 읽는다. `/admin/feedback`과 `/admin/advice`는 같은
Cloudflare Access 정책으로 보호하지만 데이터는 서로 다른 D1에 저장한다.

훈수 DB는 Cloudflare 인증 후 한 번만 별도로 만든다.

```sh
npx wrangler d1 create cocktail-fridge-advice --location=apac
```

명령이 출력한 `database_id`로 `wrangler.toml`의 `ADVICE_DB` 블록을
활성화한 뒤 마이그레이션하고 Worker를 배포한다.

```sh
npx wrangler d1 migrations apply cocktail-fridge-advice --remote
npm run deploy
```

바인딩 전에는 `/advice`만 `503 advice_unavailable`로 닫히며 기존 문의와
카탈로그 API는 계속 동작한다.

## Future catalog updates

Upload only additional recipes and required ingredient definitions. Update all child tables and `meta.data_version` together in one transaction, increasing the version only when the catalog is ready. Preserve existing remote recipes: the client replaces its previous remote catalog with the complete new payload. Use recipe IDs distinct from bundled recipes, because bundled IDs take precedence. Remote images must use HTTPS URLs accessible to the app or assets already bundled in the released app.

Do not run `db:seed:remote` against production. `seed/seed.sql` is an old development catalog, clears catalog tables and contains bundled recipes. Keep production at version 0 until the first remote additions are ready.
