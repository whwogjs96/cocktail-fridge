# Google Play 등록 자료

술장고 `0.0.1 (1)`의 Google Play 최초 등록에 사용하는 자료다. 기본 언어는
`한국어(대한민국) / ko-KR`로 설정한다.

## 업로드 파일

| Play Console 항목 | 저장소 파일 |
| --- | --- |
| 앱 아이콘 | `assets/play-store/graphics/app-icon.png` |
| 그래픽 이미지 | `assets/play-store/graphics/feature-graphic.jpg` |
| 휴대전화 스크린샷 | `assets/play-store/screenshots/ko-KR/`의 6개 PNG |
| 한국어 앱 이름 | `listing/ko-KR/title.txt` |
| 한국어 간단한 설명 | `listing/ko-KR/short-description.txt` |
| 한국어 자세한 설명 | `listing/ko-KR/full-description.txt` |
| 한국어 출시 노트 | `listing/ko-KR/release-notes-0.0.1.txt` |
| 영어 등록정보 | `listing/en-US/` |
| 앱 콘텐츠 답변 | `declarations/app-content.md` |
| 데이터 보안 답변 | `declarations/data-safety.md` |
| 제출 전 점검 | `release-checklist.md` |

## 기본 등록값

- 앱 또는 게임: 앱
- 앱 이름: 술장고
- 기본 언어: 한국어(대한민국)
- 앱 카테고리: 음식 및 음료(Food and Drink)
- 가격: 무료
- 패키지 이름: `com.niaka.cocktail_fridge`
- 버전 이름 / 코드: `0.0.1 / 1`
- 문의 이메일: `niakaCho96@gmail.com`
- 개인정보처리방침: <https://cocktail-fridge-api.whwogjs96.workers.dev/privacy>
- 광고 포함: 아니요
- 로그인 또는 심사 계정: 필요 없음
- 대상 연령: 만 18세 이상

Google Play은 앱 이름 30자, 간단한 설명 80자, 자세한 설명 4,000자 제한을
적용한다. 휴대전화 스크린샷은 2~8장 등록할 수 있으며, 이 저장소에는 실제 앱
화면을 캡처한 1080x1920 PNG 6장이 있다.

## 공식 기준

- [앱 생성 및 스토어 등록정보](https://support.google.com/googleplay/android-developer/answer/9859152)
- [미리보기 이미지 규격](https://support.google.com/googleplay/android-developer/answer/9866151)
- [데이터 보안 작성 기준](https://support.google.com/googleplay/android-developer/answer/10787469)
- [앱 콘텐츠 및 심사 준비](https://support.google.com/googleplay/android-developer/answer/9859455)

앱의 수집 항목, SDK, 광고, 로그인 기능이 바뀌면 등록정보보다 먼저
`declarations/data-safety.md`와 개인정보처리방침을 다시 검토한다.
