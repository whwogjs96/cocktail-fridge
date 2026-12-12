# Cocktail Fridge catalog API

Production: https://cocktail-fridge-api.whwogjs96.workers.dev

- Worker: `cocktail-fridge-api`
- D1: `cocktail-fridge` (APAC)
- Advice D1: `cocktail-fridge-advice` (문의 DB와 분리)
- User D1: `cocktail-fridge-users` (계정·세션·백업 전용)
- User photos: private R2 bucket `cocktail-fridge-user-photos`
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
npx wrangler d1 migrations apply cocktail-fridge-users --remote
npm run deploy
```

## App connection

```sh
flutter build appbundle \
  --dart-define=API_BASE_URL=https://cocktail-fridge-api.whwogjs96.workers.dev \
  --dart-define=GOOGLE_SERVER_CLIENT_ID=<web-oauth-client-id>
```

Run the Flutter command from the repository root. Production API is the app default. Each app launch checks for a newer catalog in the background; Settings > Sync now also supports manual updates. Local recipes remain available while syncing and when offline.

## Social login and cloud backup

The app remains local-first and does not require an account. A signed-in user can
explicitly upload a complete snapshot of My Bar and favorites. Bottle photos are
uploaded with that snapshot and restored into app-owned storage on another device.

1. Apply `user_migrations` to `cocktail-fridge-users`.
2. Create Google OAuth clients for Android package
   `com.niaka.cocktail_fridge` and the production signing SHA fingerprints.
3. Store the web OAuth client id in the Worker and pass the same value to Flutter.

```sh
npx wrangler d1 migrations apply cocktail-fridge-users --remote
npx wrangler secret put GOOGLE_CLIENT_IDS
```

The private `cocktail-fridge-user-photos` R2 bucket is active. D1 tracks each
photo's byte size and rejects writes above the global 8 GiB application limit,
leaving a margin below R2's free storage allowance. Completing a backup removes
photos no longer referenced by that snapshot. The daily scheduled job also
removes uploads that remain unreferenced for more than 24 hours. This is an
application-level guard; Cloudflare itself does not provide a billing hard cap.

Android certificate fingerprints currently used by this repository:

| Build | SHA-1 | SHA-256 |
| --- | --- | --- |
| Debug | `17:A3:6E:FA:DF:3A:F8:3C:8F:75:8F:5F:02:A7:57:46:2C:D5:AC:24` | `F7:7D:45:E0:C0:BD:10:08:1C:6C:CF:6D:0D:CE:FB:D9:7F:26:5F:0D:DD:65:83:FA:47:F5:BE:AA:28:80:17:09` |
| Upload key | `99:84:30:CD:F9:AD:2F:C2:51:AA:1A:4D:C6:CA:E9:DE:05:6B:86:1D` | `DD:94:34:F5:F8:D5:FD:3A:05:D4:BF:8E:83:31:FD:C9:AA:97:83:60:77:39:49:FB:D5:FA:B8:8C:4C:71:85:BE` |

The Play App Signing certificate is different from the upload key. Add its SHA-1
and SHA-256 from Play Console before testing a build installed from Google Play.

For iOS, also register bundle id `com.niaka.cocktailFridge`, enable Sign in with
Apple, configure an iOS Google OAuth client and URL scheme, and set:

```sh
npx wrangler secret put APPLE_CLIENT_IDS
flutter build ios \
  --dart-define=GOOGLE_SERVER_CLIENT_ID=<web-oauth-client-id> \
  --dart-define=GOOGLE_IOS_CLIENT_ID=<ios-oauth-client-id>
```

`GOOGLE_CLIENT_IDS` and `APPLE_CLIENT_IDS` accept comma-separated audiences when
multiple mobile clients share the backend. OAuth secrets and client ids that are
not public build configuration must never be committed.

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
