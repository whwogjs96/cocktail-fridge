# 도수(ABV) 처리 기준

레시피 도수를 어떻게 정하고 저장하는지에 대한 기준이다. 레시피를 추가할 때마다 판단이 필요한 부분이라 따로 정리해 둔다.

## 1. 왜 단일 숫자가 아니라 범위인가

칵테일 도수는 하나로 떨어지지 않는다. 같은 레시피라도 다음 이유로 값이 달라진다.

- **제품 편차**: 트리플 섹만 해도 제품에 따라 15~40%다. 소주도 16~20도로 제품마다 다르다.
- **희석 가정**: 얼음이 얼마나 녹는지에 따라 총 부피가 달라진다. 같은 식으로 계산해도 희석률을 15%로 보느냐 25%로 보느냐에 따라 결과가 크게 벌어진다.
- **레시피 변형**: 이름이 같아도 출처마다 비율이 다르다. 실제로 마가리타는 출처에 따라 18~30%로 갈린다.

그래서 `Recipe.abv`는 `AbvRange`(min, max) 값 객체로 저장한다.

## 2. AbvRange 사용 규칙

```dart
const AbvRange(7, 10)      // 범위 — 추정치일 때
const AbvRange.exact(16)   // 단일값 — 출처가 확인된 값일 때 (min == max)
```

- **출처가 확인된 값은 `exact`를 쓴다.** 범위로 임의 확장하지 않는다.
- **추정치는 범위로 쓴다.** 단일값으로 적어서 확정된 사실처럼 보이게 하지 않는다.
- 표시는 `formatAbvRange()`가 처리한다. `exact`는 `16%`, 범위는 `7~10%`로 렌더링된다.
- 도수순 정렬은 `midpoint`(중앙값) 기준이다. 넓은 범위가 한쪽 끝만으로 순위가 튀는 것을 막는다.

## 3. 계산식

$$\text{ABV} = \frac{\sum (\text{재료 용량} \times \text{재료 도수})}{(\text{재료 부피 합}) \times (1 + d)} \times 100$$

분모에 **얼음이 녹아 들어간 물까지 포함**하는 것이 핵심이다. 빼먹으면 실제보다 높게 나온다.

희석률 `d`는 제조법에 따라 다르다.

| 제조법 | 희석률 `d` | 이유 |
|---|---|---|
| build | 약 0.15 | 얼음 위에 붓고 가볍게 젓는 정도 |
| stir | 약 0.20 | 얼음과 접촉 시간이 김 |
| shake | 약 0.25 | 얼음이 깨지며 가장 많이 녹음 |

가니시는 계산에서 제외한다.

### 예시 — 사이드카

브랜디 45ml(40%) + 코앵트로 20ml(40%) + 레몬주스 20ml(0%), shake

```
순수 알코올 = 45×0.40 + 20×0.40 = 26.0 ml
총 부피     = (45+20+20) × 1.25  = 106.25 ml
ABV        = 26.0 / 106.25 × 100 = 24.5%
```

다만 이 값은 참고용이다. 실제 기재값은 19.08%인데, 출처가 희석을 더 크게 잡고 물 5ml를 재료에 명시하기 때문이다. **계산식은 대략적인 검산용으로만 쓰고, 출처가 있으면 출처 값을 우선한다.**

## 4. 출처

레시피별 ABV를 명시하는 신뢰할 만한 단일 출처는 [Difford's Guide](https://www.diffordsguide.com/)다.

**단, 레시피 구성이 실질적으로 같을 때만 가져온다.** 이름이 같아도 재료가 다르면 다른 술이다.

현재 `exact`로 들어간 값과 출처는 다음과 같다.

| 레시피 | 값 | 출처 |
|---|---|---|
| 위스키 사워 | 16% | [Whiskey Sour](https://www.diffordsguide.com/cocktails/recipe/2083/whiskey-sour-diffords-recipe) |
| 마가리타 | 20.9% | [Margarita On-the-rocks](https://www.diffordsguide.com/cocktails/recipe/1255/margarita-on-the-rocks-diffords-recipe) |
| 팔로마 | 8.9% | [Paloma (Simple)](https://www.diffordsguide.com/cocktails/recipe/3299/paloma-simple) |
| 모스코 뮬 | 10.8% | [Moscow Mule](https://www.diffordsguide.com/cocktails/recipe/1366/moscow-mule) |
| 에스프레소 마티니 | 18.6% | [Espresso Martini](https://www.diffordsguide.com/cocktails/recipe/725/espresso-martini) |
| 사이드카 | 19.1% | [Sidecar](https://www.diffordsguide.com/cocktails/recipe/4791/sidecar) |

표시가 소수점 1자리까지라 출처 값을 반올림해 넣었다 (8.87 → 8.9).

### 출처 값을 쓰지 않은 사례

- **데킬라 선라이즈**: 출처는 12.29%지만 해당 레시피에는 큐라소 22.5ml와 크렘 드 카시스가 추가로 들어간다. 우리 구성과 달라서 쓰지 않았다.
- **스크루드라이버**: 출처는 13.74%지만 보드카 비중이 훨씬 높은 레시피다.
- **모히토, 럼 콕**: 출처가 "계산에 필요한 정보 부족"으로 ABV를 표기하지 않는다.
- **소주 3종, 깔루아 콜드브루, 베일리스 밀크**: 표준 레시피 자체가 없어 검색으로 값이 나오지 않는다.

## 5. 저장 구조

로컬 SQLite와 D1 모두 컬럼 2개로 저장한다. 둘 다 `NOT NULL`이다.

```sql
alcohol_by_volume_min REAL NOT NULL,
alcohol_by_volume_max REAL NOT NULL,
```

서버 API는 `alcoholByVolumeMin` / `alcoholByVolumeMax` 두 필드를 모두 보낸다. 단일값 레시피는 같은 숫자를 두 번 보낸다.

## 6. 남은 과제

현재 `alcoholByVolume`은 손으로 적는 값이라 오차가 있다. 계산으로 유도하려면 두 가지가 선행돼야 한다.

1. **`Ingredient`에 도수 필드 추가** — 지금은 `isAlcoholic` 불리언만 있어 도수 정보가 없다.
2. **`amountText`의 구조화** — 자유 문자열이라 `'45ml'`은 파싱되지만 `'2스푼'`, `'1/4개'`, `'잔 테두리'`는 안 된다. 숫자 용량 필드를 따로 둬야 한다.

재료 카탈로그 전체에 도수를 채우는 작업이 필요해서, 레시피를 늘리는 단계에서는 손으로 적은 값을 유지한다.

## 7. 주의

이 값은 정렬과 상세 화면 배지 표시에만 쓴다. **안전 경고나 음주량 계산 용도가 아니다.** 그런 용도로 쓰려면 위의 "남은 과제"를 먼저 해결해야 한다.
