// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appName => '술장고';

  @override
  String get bootstrapLoading => '술장고를 준비하고 있어요';

  @override
  String get bootstrapFailedTitle => '앱을 시작하지 못했어요';

  @override
  String get bootstrapFailedMessage =>
      '잠시 후 다시 시도해 주세요. 계속 문제가 생기면 앱을 완전히 종료한 뒤 다시 열어주세요.';

  @override
  String get bootstrapRetry => '다시 시도';

  @override
  String get tabRecipes => '레시피';

  @override
  String get tabFavorites => '좋아요';

  @override
  String get tabMyBar => '내 술장';

  @override
  String get tooltipSearch => '검색';

  @override
  String get tooltipFavorite => '좋아요';

  @override
  String get tooltipSettings => '설정';

  @override
  String get tooltipSort => '정렬';

  @override
  String get sortByName => '이름순';

  @override
  String get sortByOwned => '가진 재료순';

  @override
  String get sortByAbvDesc => '도수 높은 순';

  @override
  String get sortByAbvAsc => '도수 낮은 순';

  @override
  String get recipesHeadline => '원하는 칵테일을 찾아보세요';

  @override
  String get recipesSummary => '바로 가능 1개 · 조금만 사면 가능 2개';

  @override
  String recipesSummaryCount(int ready, int almost) {
    return '바로 가능 $ready개 · 조금만 사면 $almost개';
  }

  @override
  String get recipesEmpty => '조건에 맞는 레시피가 없어요';

  @override
  String get recipeIngredientsTitle => '필요한 재료';

  @override
  String get recipeStepsTitle => '만드는 법';

  @override
  String get badgeReadyNow => '바로 가능';

  @override
  String badgeAlmostReady(int count) {
    return '$count개만 더 있으면 돼요';
  }

  @override
  String get difficultyEasy => '쉬움';

  @override
  String get difficultyMedium => '보통';

  @override
  String get difficultyHard => '어려움';

  @override
  String abvLabel(String abv) {
    return '$abv%';
  }

  @override
  String get filterAll => '전체';

  @override
  String get filterReadyNow => '바로 가능';

  @override
  String get filterAlmostReady => '조금만 사면 가능';

  @override
  String get ownedIngredients => '보유 중';

  @override
  String get missingIngredients => '사야 함';

  @override
  String get none => '없음';

  @override
  String get recipeWhiskeyHighball => '위스키 하이볼';

  @override
  String get recipeWhiskeyHighballMessage => '토닉워터만 있으면 바로 만들 수 있어요';

  @override
  String get recipeGinTonic => '진 토닉';

  @override
  String get recipeGinTonicMessage => '이건 지금 바로 만들 수 있어요';

  @override
  String get recipeKahluaMilk => '깔루아 밀크';

  @override
  String get recipeKahluaMilkMessage => '우유만 사면 부드럽게 완성돼요';

  @override
  String get ingredientWhiskey => '위스키';

  @override
  String get ingredientLemon => '레몬';

  @override
  String get ingredientTonicWater => '토닉워터';

  @override
  String get ingredientGin => '진';

  @override
  String get ingredientLime => '라임';

  @override
  String get ingredientKahlua => '깔루아';

  @override
  String get ingredientMilk => '우유';

  @override
  String get favoritesHeadline => '만들어지길 기대하고 있어요';

  @override
  String get favoritesDescription => '좋아요한 레시피도 내 술장 기준으로 다시 확인해요.';

  @override
  String get favoritesEmptyTitle => '아직 좋아요한 레시피가 없어요';

  @override
  String get favoritesEmptyDescription => '마음에 드는 칵테일을 저장해두면 여기에서 바로 볼 수 있어요.';

  @override
  String get myBarHeadline => '집에 있는 재료';

  @override
  String get myBarDescription => '술과 부재료를 저장해두면 만들 수 있는 레시피를 바로 보여드려요.';

  @override
  String get addIngredient => '재료 추가';

  @override
  String get ownedLiquorSection => '보유 중인 술';

  @override
  String get mixerSection => '믹서 · 부재료';

  @override
  String get myBarLiquorEmpty => '아직 등록한 술이 없어요. 집에 있는 술을 추가해보세요.';

  @override
  String get myBarMixerEmpty => '토닉워터나 주스 같은 부재료를 추가하면 만들 수 있는 레시피가 늘어나요.';

  @override
  String get summaryLiquorLabel => '보유 술';

  @override
  String get summaryMixerLabel => '부재료';

  @override
  String liquorCategoryAbv(String category, String abv) {
    return '$category · $abv%';
  }

  @override
  String get deleteIngredient => '재료 삭제';

  @override
  String get addIngredientTitle => '재료 추가';

  @override
  String get addSearchHint => '재료 이름 검색';

  @override
  String get addFilterAll => '전체';

  @override
  String get addFilterLiquor => '술';

  @override
  String get addFilterMixer => '부재료';

  @override
  String get addManualEntry => '직접 추가하기';

  @override
  String get addManualEntrySubtitle => '목록에 없는 재료';

  @override
  String addSheetTitle(String name) {
    return '$name 추가';
  }

  @override
  String get addPhotoOptional => '사진 추가 (선택)';

  @override
  String get photoSaveFailed => '사진을 저장하지 못했어요. 다시 선택해 주세요.';

  @override
  String get addProductNameOptional => '제품 이름 (선택)';

  @override
  String get addAbvOptional => '도수 (%) (선택)';

  @override
  String get addSubmit => '추가하기';

  @override
  String addedSnack(String name) {
    return '$name 추가됨';
  }

  @override
  String get addAllOwnedEmpty => '추가할 수 있는 재료를 모두 보유 중이에요';

  @override
  String get editIngredient => '수정';

  @override
  String get editLiquorTitle => '술 정보 수정';

  @override
  String get editProductNameLabel => '제품 이름';

  @override
  String get editProductNameHint => '예: 시그램 진';

  @override
  String get editAbvLabel => '도수 (%)';

  @override
  String get editAbvHint => '예: 40';

  @override
  String get commonCancel => '취소';

  @override
  String get commonSave => '저장';

  @override
  String get liquorDetailInfoTitle => '술 정보';

  @override
  String get liquorDetailCategoryLabel => '종류';

  @override
  String get liquorDetailAbvLabel => '도수';

  @override
  String get liquorDetailRecipesTitle => '이 술로 만들 수 있어요';

  @override
  String liquorDetailRecipesSummary(int ready, int total) {
    return '바로 가능 $ready개 · 관련 레시피 $total개';
  }

  @override
  String get liquorDetailRecipesEmpty => '아직 이 술로 추천할 레시피가 없어요';

  @override
  String get liquorDetailCategoryDescLabel => '종류 설명';

  @override
  String get categoryDescSpirit => '증류해서 만든 도수 높은 기본 술이에요. 칵테일의 베이스로 자주 쓰여요.';

  @override
  String get categoryDescLiqueur => '과일·향료 등을 더해 달고 향이 진한 술이에요. 맛과 향을 더할 때 써요.';

  @override
  String get categoryDescVermouth =>
      '와인에 허브와 향신료를 더한 강화 와인이에요. 마티니나 맨해튼에 자주 쓰여요.';

  @override
  String get categoryDescBitters => '소량으로 향과 쓴맛을 더하는 농축 재료예요.';

  @override
  String get categoryDescWine => '와인이나 스파클링 와인처럼 칵테일에 산미와 향을 더하는 술이에요.';

  @override
  String get categoryDescMixer => '탄산음료처럼 술과 섞어 잔을 채우는 재료예요.';

  @override
  String get categoryDescCitrus => '레몬·라임 같은 감귤류로 상큼함과 산미를 더해요.';

  @override
  String get categoryDescJuice => '과일 주스로 단맛과 과일향을 더해요.';

  @override
  String get categoryDescSyrup => '단맛을 조절하는 시럽류예요.';

  @override
  String get categoryDescDairy => '우유·크림처럼 부드러운 질감을 더하는 재료예요.';

  @override
  String get categoryDescTeaCoffee => '커피나 차처럼 향과 쌉쌀함을 더하는 재료예요.';

  @override
  String get categoryDescSpice => '소금, 시나몬, 넛맥처럼 맛의 포인트를 잡아주는 재료예요.';

  @override
  String get categoryDescFruit => '체리, 올리브, 파인애플처럼 과일감이나 식감을 더하는 재료예요.';

  @override
  String get categoryDescGarnish => '잔을 장식하거나 향을 얹는 재료예요.';

  @override
  String get categoryDescOther => '그 밖의 재료예요.';

  @override
  String get settingsTitle => '설정';

  @override
  String get settingsSectionData => '데이터';

  @override
  String get settingsSyncStatus => '동기화 상태';

  @override
  String get settingsSyncStatusValue => '로컬에만 저장됨';

  @override
  String get settingsCloudBackup => '클라우드 백업';

  @override
  String get settingsCloudBackupSubtitle => '내 술장, 좋아요와 사진을 계정에 보관';

  @override
  String get settingsCloudSignedOut => '로그인 필요';

  @override
  String get settingsSectionApp => '앱 설정';

  @override
  String get settingsLanguage => '언어';

  @override
  String get settingsLanguageValue => '시스템 기본';

  @override
  String get languageSystem => '시스템 기본';

  @override
  String get languageKorean => '한국어';

  @override
  String get languageEnglish => 'English';

  @override
  String get settingsTheme => '테마';

  @override
  String get settingsThemeValue => '밝게';

  @override
  String get themeSystem => '시스템 기본';

  @override
  String get themeLight => '밝게';

  @override
  String get themeDark => '어둡게';

  @override
  String get settingsSectionInfo => '정보';

  @override
  String get settingsContact => '문의하기';

  @override
  String get settingsAdvice => '훈수두기';

  @override
  String get settingsPrivacyPolicy => '개인정보처리방침';

  @override
  String get settingsPrivacyFailed => '개인정보처리방침을 열지 못했어요. 잠시 후 다시 시도해 주세요.';

  @override
  String get settingsVersion => '버전 정보';

  @override
  String get settingsSyncNow => '서버 데이터 동기화';

  @override
  String get settingsSyncNowSubtitle => '새로운 레시피가 있는지 확인해요';

  @override
  String get syncRunning => '확인 중…';

  @override
  String get syncUpdated => '최신 레시피를 받아왔어요';

  @override
  String get syncUpToDate => '이미 최신이에요';

  @override
  String get syncFailed => '서버에 연결하지 못했어요. 네트워크를 확인해 주세요.';

  @override
  String get deleteConfirmTitle => '삭제할까요?';

  @override
  String deleteConfirmMessage(String name) {
    return '$name을(를) 내 술장에서 지워요. 등록한 사진도 함께 삭제돼요.';
  }

  @override
  String get commonDelete => '삭제';

  @override
  String get editPhotoChange => '사진 변경';

  @override
  String get editPhotoAdd => '사진 추가';

  @override
  String get editPhotoRemove => '사진 제거';

  @override
  String get photoSourceTitle => '사진 추가';

  @override
  String get photoSourceCamera => '사진 촬영';

  @override
  String get photoSourceGallery => '앨범에서 선택';

  @override
  String get photoCameraDenied => '카메라를 사용할 수 없어요. 설정에서 카메라 권한을 켜주세요.';

  @override
  String get photoGalleryDenied => '사진을 불러올 수 없어요. 설정에서 사진 권한을 켜주세요.';

  @override
  String get contactTitle => '문의하기';

  @override
  String get contactMessageLabel => '어떤 점이 불편하셨나요?';

  @override
  String get contactMessageHint => '건의, 오류 신고, 추가했으면 하는 레시피 등 무엇이든 좋아요.';

  @override
  String get contactEmailLabel => '이메일 (선택)';

  @override
  String get contactEmailHint => '답장을 받고 싶으면 적어주세요';

  @override
  String get contactEmailNote => '적지 않으셔도 문의는 보낼 수 있어요.';

  @override
  String get contactSend => '보내기';

  @override
  String get contactSent => '문의를 보냈어요. 읽어보고 반영할게요.';

  @override
  String get contactEmptyMessage => '문의 내용을 적어주세요.';

  @override
  String get contactInvalidEmail => '이메일 주소를 다시 확인해 주세요.';

  @override
  String get contactRateLimited => '오늘은 더 보낼 수 없어요. 내일 다시 시도해 주세요.';

  @override
  String get contactFailed => '문의를 보내지 못했어요. 잠시 후 다시 시도해 주세요.';

  @override
  String get privacyConsentTitle => '개인정보 처리 동의';

  @override
  String get privacyCollectionSummary =>
      '작성 내용, 임의 기기 ID, 플랫폼, 앱 버전과 선택 입력한 이메일을 접수 처리와 반복 전송 방지를 위해 수집하며 1년간 보관합니다.';

  @override
  String get privacyCollectionConsent => '개인정보 수집·이용에 동의합니다 (필수)';

  @override
  String get privacyTransferSummary =>
      '위 정보는 전송 시 HTTPS로 Cloudflare, Inc.에 이전되어 미국·싱가포르·일본 등 국외 서버에서 접수 처리와 보관을 위해 1년간 처리됩니다.';

  @override
  String get privacyTransferConsent => '개인정보 국외 이전에 동의합니다 (필수)';

  @override
  String get privacyConsentRefusalNote =>
      '동의를 거부할 수 있으나 문의·훈수는 전송할 수 없습니다. 앱의 다른 기능은 그대로 이용할 수 있습니다.';

  @override
  String get privacyPolicyOpen => '개인정보처리방침 보기';

  @override
  String get privacyConsentRequired => '전송하려면 개인정보 수집·이용과 국외 이전에 모두 동의해 주세요.';

  @override
  String get adviceTitle => '훈수두기';

  @override
  String get adviceRecipeLabel => '어떤 칵테일에 대한 이야기인가요?';

  @override
  String get adviceRecipeSelect => '레시피를 선택해 주세요';

  @override
  String get adviceRecipeSearch => '레시피 이름 검색';

  @override
  String get adviceRecipeRequest => '레시피 추가 요청';

  @override
  String get adviceMessageLabel => '어떤 이야기를 남길까요?';

  @override
  String get adviceProblemHint => '잘못된 재료나 용량, 만드는 법 등 고칠 내용을 알려주세요.';

  @override
  String get adviceRequestHint => '추가했으면 하는 칵테일과 알고 있는 레시피를 적어주세요.';

  @override
  String get adviceSend => '훈수 보내기';

  @override
  String get adviceSent => '훈수를 보냈어요. 확인하고 반영할게요.';

  @override
  String get adviceTargetRequired => '먼저 레시피를 선택해 주세요.';

  @override
  String get adviceEmptyMessage => '남길 내용을 적어주세요.';

  @override
  String get adviceRateLimited => '오늘은 더 보낼 수 없어요. 내일 다시 시도해 주세요.';

  @override
  String get adviceFailed => '훈수를 보내지 못했어요. 잠시 후 다시 시도해 주세요.';

  @override
  String get adviceRecipesFailed => '레시피 목록을 불러오지 못했어요.';

  @override
  String get cloudBackupTitle => '클라우드 백업';

  @override
  String get cloudBackupSignedOutTitle => '로그인하고 데이터를 보관하세요';

  @override
  String get cloudBackupDescription =>
      '앱은 로그인 없이 계속 사용할 수 있어요. 로그인하면 내 술장, 좋아요와 직접 등록한 사진을 서버에 백업하고 다른 기기에서 복원할 수 있어요.';

  @override
  String get cloudCollectionConsent => '계정 식별 정보와 백업 데이터 수집·이용에 동의합니다 (필수)';

  @override
  String get cloudTransferConsent => 'Cloudflare 국외 서버로의 데이터 이전에 동의합니다 (필수)';

  @override
  String get cloudGoogleLogin => 'Google로 로그인';

  @override
  String get cloudAppleLogin => 'Apple로 로그인';

  @override
  String get cloudGoogleAccount => 'Google 계정';

  @override
  String get cloudAppleAccount => 'Apple 계정';

  @override
  String get cloudLoggedIn => '로그인됨';

  @override
  String get cloudLoginComplete => '로그인했어요.';

  @override
  String get cloudBackupStatus => '서버 백업';

  @override
  String get cloudCheckingBackup => '백업을 확인하고 있어요.';

  @override
  String get cloudNoBackup => '저장된 백업이 없어요.';

  @override
  String cloudLastBackup(String date) {
    return '마지막 백업: $date';
  }

  @override
  String get cloudBackupNow => '지금 백업';

  @override
  String get cloudBackupComplete => '사진을 포함한 데이터를 백업했어요.';

  @override
  String get cloudRestore => '백업에서 복원';

  @override
  String get cloudRestoreConfirmTitle => '서버 백업으로 복원할까요?';

  @override
  String get cloudRestoreConfirmMessage =>
      '현재 기기의 내 술장, 좋아요와 사진이 서버 백업 내용으로 교체됩니다.';

  @override
  String get cloudRestoreComplete => '서버 백업을 이 기기에 복원했어요.';

  @override
  String get cloudLogout => '로그아웃';

  @override
  String get cloudDeleteBackup => '서버 백업 삭제';

  @override
  String get cloudDeleteBackupConfirmTitle => '서버 백업을 삭제할까요?';

  @override
  String get cloudDeleteBackupConfirmMessage =>
      '서버에 저장된 데이터와 사진만 삭제됩니다. 현재 기기의 데이터는 유지됩니다.';

  @override
  String get cloudDeleteBackupComplete => '서버 백업을 삭제했어요.';

  @override
  String get cloudDeleteAccount => '계정 및 서버 데이터 삭제';

  @override
  String get cloudDeleteAccountConfirmTitle => '계정을 삭제할까요?';

  @override
  String get cloudDeleteAccountConfirmMessage =>
      '로그인 계정 연결과 서버 백업, 사진이 모두 삭제됩니다. 현재 기기의 데이터는 유지됩니다.';

  @override
  String get cloudDeleteAccountComplete => '계정과 서버 데이터를 삭제했어요.';

  @override
  String get cloudAuthNotConfigured => '소셜 로그인 설정이 아직 완료되지 않았어요.';

  @override
  String get cloudPhotoStorageUnavailable => '사진 백업 저장소가 아직 준비되지 않았어요.';

  @override
  String get cloudStorageLimitReached =>
      '서버 사진 저장 공간이 가득 찼어요. 오래된 백업 사진을 정리한 뒤 다시 시도해 주세요.';

  @override
  String get cloudSessionExpired => '로그인 세션이 만료됐어요. 다시 로그인해 주세요.';

  @override
  String get cloudActionFailed => '요청을 처리하지 못했어요. 잠시 후 다시 시도해 주세요.';
}
