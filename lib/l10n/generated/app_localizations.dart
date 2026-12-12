import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ko.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ko'),
  ];

  /// No description provided for @appName.
  ///
  /// In ko, this message translates to:
  /// **'술장고'**
  String get appName;

  /// No description provided for @bootstrapLoading.
  ///
  /// In ko, this message translates to:
  /// **'술장고를 준비하고 있어요'**
  String get bootstrapLoading;

  /// No description provided for @bootstrapFailedTitle.
  ///
  /// In ko, this message translates to:
  /// **'앱을 시작하지 못했어요'**
  String get bootstrapFailedTitle;

  /// No description provided for @bootstrapFailedMessage.
  ///
  /// In ko, this message translates to:
  /// **'잠시 후 다시 시도해 주세요. 계속 문제가 생기면 앱을 완전히 종료한 뒤 다시 열어주세요.'**
  String get bootstrapFailedMessage;

  /// No description provided for @bootstrapRetry.
  ///
  /// In ko, this message translates to:
  /// **'다시 시도'**
  String get bootstrapRetry;

  /// No description provided for @tabRecipes.
  ///
  /// In ko, this message translates to:
  /// **'레시피'**
  String get tabRecipes;

  /// No description provided for @tabFavorites.
  ///
  /// In ko, this message translates to:
  /// **'좋아요'**
  String get tabFavorites;

  /// No description provided for @tabMyBar.
  ///
  /// In ko, this message translates to:
  /// **'내 술장'**
  String get tabMyBar;

  /// No description provided for @tooltipSearch.
  ///
  /// In ko, this message translates to:
  /// **'검색'**
  String get tooltipSearch;

  /// No description provided for @tooltipFavorite.
  ///
  /// In ko, this message translates to:
  /// **'좋아요'**
  String get tooltipFavorite;

  /// No description provided for @tooltipSettings.
  ///
  /// In ko, this message translates to:
  /// **'설정'**
  String get tooltipSettings;

  /// No description provided for @tooltipSort.
  ///
  /// In ko, this message translates to:
  /// **'정렬'**
  String get tooltipSort;

  /// No description provided for @sortByName.
  ///
  /// In ko, this message translates to:
  /// **'이름순'**
  String get sortByName;

  /// No description provided for @sortByOwned.
  ///
  /// In ko, this message translates to:
  /// **'가진 재료순'**
  String get sortByOwned;

  /// No description provided for @sortByAbvDesc.
  ///
  /// In ko, this message translates to:
  /// **'도수 높은 순'**
  String get sortByAbvDesc;

  /// No description provided for @sortByAbvAsc.
  ///
  /// In ko, this message translates to:
  /// **'도수 낮은 순'**
  String get sortByAbvAsc;

  /// No description provided for @recipesHeadline.
  ///
  /// In ko, this message translates to:
  /// **'원하는 칵테일을 찾아보세요'**
  String get recipesHeadline;

  /// No description provided for @recipesSummary.
  ///
  /// In ko, this message translates to:
  /// **'바로 가능 1개 · 조금만 사면 가능 2개'**
  String get recipesSummary;

  /// No description provided for @recipesSummaryCount.
  ///
  /// In ko, this message translates to:
  /// **'바로 가능 {ready}개 · 조금만 사면 {almost}개'**
  String recipesSummaryCount(int ready, int almost);

  /// No description provided for @recipesEmpty.
  ///
  /// In ko, this message translates to:
  /// **'조건에 맞는 레시피가 없어요'**
  String get recipesEmpty;

  /// No description provided for @recipeIngredientsTitle.
  ///
  /// In ko, this message translates to:
  /// **'필요한 재료'**
  String get recipeIngredientsTitle;

  /// No description provided for @recipeStepsTitle.
  ///
  /// In ko, this message translates to:
  /// **'만드는 법'**
  String get recipeStepsTitle;

  /// No description provided for @badgeReadyNow.
  ///
  /// In ko, this message translates to:
  /// **'바로 가능'**
  String get badgeReadyNow;

  /// No description provided for @badgeAlmostReady.
  ///
  /// In ko, this message translates to:
  /// **'{count}개만 더 있으면 돼요'**
  String badgeAlmostReady(int count);

  /// No description provided for @difficultyEasy.
  ///
  /// In ko, this message translates to:
  /// **'쉬움'**
  String get difficultyEasy;

  /// No description provided for @difficultyMedium.
  ///
  /// In ko, this message translates to:
  /// **'보통'**
  String get difficultyMedium;

  /// No description provided for @difficultyHard.
  ///
  /// In ko, this message translates to:
  /// **'어려움'**
  String get difficultyHard;

  /// No description provided for @abvLabel.
  ///
  /// In ko, this message translates to:
  /// **'{abv}%'**
  String abvLabel(String abv);

  /// No description provided for @filterAll.
  ///
  /// In ko, this message translates to:
  /// **'전체'**
  String get filterAll;

  /// No description provided for @filterReadyNow.
  ///
  /// In ko, this message translates to:
  /// **'바로 가능'**
  String get filterReadyNow;

  /// No description provided for @filterAlmostReady.
  ///
  /// In ko, this message translates to:
  /// **'조금만 사면 가능'**
  String get filterAlmostReady;

  /// No description provided for @ownedIngredients.
  ///
  /// In ko, this message translates to:
  /// **'보유 중'**
  String get ownedIngredients;

  /// No description provided for @missingIngredients.
  ///
  /// In ko, this message translates to:
  /// **'사야 함'**
  String get missingIngredients;

  /// No description provided for @none.
  ///
  /// In ko, this message translates to:
  /// **'없음'**
  String get none;

  /// No description provided for @recipeWhiskeyHighball.
  ///
  /// In ko, this message translates to:
  /// **'위스키 하이볼'**
  String get recipeWhiskeyHighball;

  /// No description provided for @recipeWhiskeyHighballMessage.
  ///
  /// In ko, this message translates to:
  /// **'토닉워터만 있으면 바로 만들 수 있어요'**
  String get recipeWhiskeyHighballMessage;

  /// No description provided for @recipeGinTonic.
  ///
  /// In ko, this message translates to:
  /// **'진 토닉'**
  String get recipeGinTonic;

  /// No description provided for @recipeGinTonicMessage.
  ///
  /// In ko, this message translates to:
  /// **'이건 지금 바로 만들 수 있어요'**
  String get recipeGinTonicMessage;

  /// No description provided for @recipeKahluaMilk.
  ///
  /// In ko, this message translates to:
  /// **'깔루아 밀크'**
  String get recipeKahluaMilk;

  /// No description provided for @recipeKahluaMilkMessage.
  ///
  /// In ko, this message translates to:
  /// **'우유만 사면 부드럽게 완성돼요'**
  String get recipeKahluaMilkMessage;

  /// No description provided for @ingredientWhiskey.
  ///
  /// In ko, this message translates to:
  /// **'위스키'**
  String get ingredientWhiskey;

  /// No description provided for @ingredientLemon.
  ///
  /// In ko, this message translates to:
  /// **'레몬'**
  String get ingredientLemon;

  /// No description provided for @ingredientTonicWater.
  ///
  /// In ko, this message translates to:
  /// **'토닉워터'**
  String get ingredientTonicWater;

  /// No description provided for @ingredientGin.
  ///
  /// In ko, this message translates to:
  /// **'진'**
  String get ingredientGin;

  /// No description provided for @ingredientLime.
  ///
  /// In ko, this message translates to:
  /// **'라임'**
  String get ingredientLime;

  /// No description provided for @ingredientKahlua.
  ///
  /// In ko, this message translates to:
  /// **'깔루아'**
  String get ingredientKahlua;

  /// No description provided for @ingredientMilk.
  ///
  /// In ko, this message translates to:
  /// **'우유'**
  String get ingredientMilk;

  /// No description provided for @favoritesHeadline.
  ///
  /// In ko, this message translates to:
  /// **'만들어지길 기대하고 있어요'**
  String get favoritesHeadline;

  /// No description provided for @favoritesDescription.
  ///
  /// In ko, this message translates to:
  /// **'좋아요한 레시피도 내 술장 기준으로 다시 확인해요.'**
  String get favoritesDescription;

  /// No description provided for @favoritesEmptyTitle.
  ///
  /// In ko, this message translates to:
  /// **'아직 좋아요한 레시피가 없어요'**
  String get favoritesEmptyTitle;

  /// No description provided for @favoritesEmptyDescription.
  ///
  /// In ko, this message translates to:
  /// **'마음에 드는 칵테일을 저장해두면 여기에서 바로 볼 수 있어요.'**
  String get favoritesEmptyDescription;

  /// No description provided for @myBarHeadline.
  ///
  /// In ko, this message translates to:
  /// **'집에 있는 재료'**
  String get myBarHeadline;

  /// No description provided for @myBarDescription.
  ///
  /// In ko, this message translates to:
  /// **'술과 부재료를 저장해두면 만들 수 있는 레시피를 바로 보여드려요.'**
  String get myBarDescription;

  /// No description provided for @addIngredient.
  ///
  /// In ko, this message translates to:
  /// **'재료 추가'**
  String get addIngredient;

  /// No description provided for @ownedLiquorSection.
  ///
  /// In ko, this message translates to:
  /// **'보유 중인 술'**
  String get ownedLiquorSection;

  /// No description provided for @mixerSection.
  ///
  /// In ko, this message translates to:
  /// **'믹서 · 부재료'**
  String get mixerSection;

  /// No description provided for @myBarLiquorEmpty.
  ///
  /// In ko, this message translates to:
  /// **'아직 등록한 술이 없어요. 집에 있는 술을 추가해보세요.'**
  String get myBarLiquorEmpty;

  /// No description provided for @myBarMixerEmpty.
  ///
  /// In ko, this message translates to:
  /// **'토닉워터나 주스 같은 부재료를 추가하면 만들 수 있는 레시피가 늘어나요.'**
  String get myBarMixerEmpty;

  /// No description provided for @summaryLiquorLabel.
  ///
  /// In ko, this message translates to:
  /// **'보유 술'**
  String get summaryLiquorLabel;

  /// No description provided for @summaryMixerLabel.
  ///
  /// In ko, this message translates to:
  /// **'부재료'**
  String get summaryMixerLabel;

  /// No description provided for @liquorCategoryAbv.
  ///
  /// In ko, this message translates to:
  /// **'{category} · {abv}%'**
  String liquorCategoryAbv(String category, String abv);

  /// No description provided for @deleteIngredient.
  ///
  /// In ko, this message translates to:
  /// **'재료 삭제'**
  String get deleteIngredient;

  /// No description provided for @addIngredientTitle.
  ///
  /// In ko, this message translates to:
  /// **'재료 추가'**
  String get addIngredientTitle;

  /// No description provided for @addSearchHint.
  ///
  /// In ko, this message translates to:
  /// **'재료 이름 검색'**
  String get addSearchHint;

  /// No description provided for @addFilterAll.
  ///
  /// In ko, this message translates to:
  /// **'전체'**
  String get addFilterAll;

  /// No description provided for @addFilterLiquor.
  ///
  /// In ko, this message translates to:
  /// **'술'**
  String get addFilterLiquor;

  /// No description provided for @addFilterMixer.
  ///
  /// In ko, this message translates to:
  /// **'부재료'**
  String get addFilterMixer;

  /// No description provided for @addManualEntry.
  ///
  /// In ko, this message translates to:
  /// **'직접 추가하기'**
  String get addManualEntry;

  /// No description provided for @addManualEntrySubtitle.
  ///
  /// In ko, this message translates to:
  /// **'목록에 없는 재료'**
  String get addManualEntrySubtitle;

  /// No description provided for @addSheetTitle.
  ///
  /// In ko, this message translates to:
  /// **'{name} 추가'**
  String addSheetTitle(String name);

  /// No description provided for @addPhotoOptional.
  ///
  /// In ko, this message translates to:
  /// **'사진 추가 (선택)'**
  String get addPhotoOptional;

  /// No description provided for @photoSaveFailed.
  ///
  /// In ko, this message translates to:
  /// **'사진을 저장하지 못했어요. 다시 선택해 주세요.'**
  String get photoSaveFailed;

  /// No description provided for @addProductNameOptional.
  ///
  /// In ko, this message translates to:
  /// **'제품 이름 (선택)'**
  String get addProductNameOptional;

  /// No description provided for @addAbvOptional.
  ///
  /// In ko, this message translates to:
  /// **'도수 (%) (선택)'**
  String get addAbvOptional;

  /// No description provided for @addSubmit.
  ///
  /// In ko, this message translates to:
  /// **'추가하기'**
  String get addSubmit;

  /// No description provided for @addedSnack.
  ///
  /// In ko, this message translates to:
  /// **'{name} 추가됨'**
  String addedSnack(String name);

  /// No description provided for @addAllOwnedEmpty.
  ///
  /// In ko, this message translates to:
  /// **'추가할 수 있는 재료를 모두 보유 중이에요'**
  String get addAllOwnedEmpty;

  /// No description provided for @editIngredient.
  ///
  /// In ko, this message translates to:
  /// **'수정'**
  String get editIngredient;

  /// No description provided for @editLiquorTitle.
  ///
  /// In ko, this message translates to:
  /// **'술 정보 수정'**
  String get editLiquorTitle;

  /// No description provided for @editProductNameLabel.
  ///
  /// In ko, this message translates to:
  /// **'제품 이름'**
  String get editProductNameLabel;

  /// No description provided for @editProductNameHint.
  ///
  /// In ko, this message translates to:
  /// **'예: 시그램 진'**
  String get editProductNameHint;

  /// No description provided for @editAbvLabel.
  ///
  /// In ko, this message translates to:
  /// **'도수 (%)'**
  String get editAbvLabel;

  /// No description provided for @editAbvHint.
  ///
  /// In ko, this message translates to:
  /// **'예: 40'**
  String get editAbvHint;

  /// No description provided for @commonCancel.
  ///
  /// In ko, this message translates to:
  /// **'취소'**
  String get commonCancel;

  /// No description provided for @commonSave.
  ///
  /// In ko, this message translates to:
  /// **'저장'**
  String get commonSave;

  /// No description provided for @liquorDetailInfoTitle.
  ///
  /// In ko, this message translates to:
  /// **'술 정보'**
  String get liquorDetailInfoTitle;

  /// No description provided for @liquorDetailCategoryLabel.
  ///
  /// In ko, this message translates to:
  /// **'종류'**
  String get liquorDetailCategoryLabel;

  /// No description provided for @liquorDetailAbvLabel.
  ///
  /// In ko, this message translates to:
  /// **'도수'**
  String get liquorDetailAbvLabel;

  /// No description provided for @liquorDetailRecipesTitle.
  ///
  /// In ko, this message translates to:
  /// **'이 술로 만들 수 있어요'**
  String get liquorDetailRecipesTitle;

  /// No description provided for @liquorDetailRecipesSummary.
  ///
  /// In ko, this message translates to:
  /// **'바로 가능 {ready}개 · 관련 레시피 {total}개'**
  String liquorDetailRecipesSummary(int ready, int total);

  /// No description provided for @liquorDetailRecipesEmpty.
  ///
  /// In ko, this message translates to:
  /// **'아직 이 술로 추천할 레시피가 없어요'**
  String get liquorDetailRecipesEmpty;

  /// No description provided for @liquorDetailCategoryDescLabel.
  ///
  /// In ko, this message translates to:
  /// **'종류 설명'**
  String get liquorDetailCategoryDescLabel;

  /// No description provided for @categoryDescSpirit.
  ///
  /// In ko, this message translates to:
  /// **'증류해서 만든 도수 높은 기본 술이에요. 칵테일의 베이스로 자주 쓰여요.'**
  String get categoryDescSpirit;

  /// No description provided for @categoryDescLiqueur.
  ///
  /// In ko, this message translates to:
  /// **'과일·향료 등을 더해 달고 향이 진한 술이에요. 맛과 향을 더할 때 써요.'**
  String get categoryDescLiqueur;

  /// No description provided for @categoryDescVermouth.
  ///
  /// In ko, this message translates to:
  /// **'와인에 허브와 향신료를 더한 강화 와인이에요. 마티니나 맨해튼에 자주 쓰여요.'**
  String get categoryDescVermouth;

  /// No description provided for @categoryDescBitters.
  ///
  /// In ko, this message translates to:
  /// **'소량으로 향과 쓴맛을 더하는 농축 재료예요.'**
  String get categoryDescBitters;

  /// No description provided for @categoryDescWine.
  ///
  /// In ko, this message translates to:
  /// **'와인이나 스파클링 와인처럼 칵테일에 산미와 향을 더하는 술이에요.'**
  String get categoryDescWine;

  /// No description provided for @categoryDescMixer.
  ///
  /// In ko, this message translates to:
  /// **'탄산음료처럼 술과 섞어 잔을 채우는 재료예요.'**
  String get categoryDescMixer;

  /// No description provided for @categoryDescCitrus.
  ///
  /// In ko, this message translates to:
  /// **'레몬·라임 같은 감귤류로 상큼함과 산미를 더해요.'**
  String get categoryDescCitrus;

  /// No description provided for @categoryDescJuice.
  ///
  /// In ko, this message translates to:
  /// **'과일 주스로 단맛과 과일향을 더해요.'**
  String get categoryDescJuice;

  /// No description provided for @categoryDescSyrup.
  ///
  /// In ko, this message translates to:
  /// **'단맛을 조절하는 시럽류예요.'**
  String get categoryDescSyrup;

  /// No description provided for @categoryDescDairy.
  ///
  /// In ko, this message translates to:
  /// **'우유·크림처럼 부드러운 질감을 더하는 재료예요.'**
  String get categoryDescDairy;

  /// No description provided for @categoryDescTeaCoffee.
  ///
  /// In ko, this message translates to:
  /// **'커피나 차처럼 향과 쌉쌀함을 더하는 재료예요.'**
  String get categoryDescTeaCoffee;

  /// No description provided for @categoryDescSpice.
  ///
  /// In ko, this message translates to:
  /// **'소금, 시나몬, 넛맥처럼 맛의 포인트를 잡아주는 재료예요.'**
  String get categoryDescSpice;

  /// No description provided for @categoryDescFruit.
  ///
  /// In ko, this message translates to:
  /// **'체리, 올리브, 파인애플처럼 과일감이나 식감을 더하는 재료예요.'**
  String get categoryDescFruit;

  /// No description provided for @categoryDescGarnish.
  ///
  /// In ko, this message translates to:
  /// **'잔을 장식하거나 향을 얹는 재료예요.'**
  String get categoryDescGarnish;

  /// No description provided for @categoryDescOther.
  ///
  /// In ko, this message translates to:
  /// **'그 밖의 재료예요.'**
  String get categoryDescOther;

  /// No description provided for @settingsTitle.
  ///
  /// In ko, this message translates to:
  /// **'설정'**
  String get settingsTitle;

  /// No description provided for @settingsSectionData.
  ///
  /// In ko, this message translates to:
  /// **'데이터'**
  String get settingsSectionData;

  /// No description provided for @settingsSyncStatus.
  ///
  /// In ko, this message translates to:
  /// **'동기화 상태'**
  String get settingsSyncStatus;

  /// No description provided for @settingsSyncStatusValue.
  ///
  /// In ko, this message translates to:
  /// **'로컬에만 저장됨'**
  String get settingsSyncStatusValue;

  /// No description provided for @settingsCloudBackup.
  ///
  /// In ko, this message translates to:
  /// **'클라우드 백업'**
  String get settingsCloudBackup;

  /// No description provided for @settingsCloudBackupSubtitle.
  ///
  /// In ko, this message translates to:
  /// **'내 술장, 좋아요와 사진을 계정에 보관'**
  String get settingsCloudBackupSubtitle;

  /// No description provided for @settingsCloudSignedOut.
  ///
  /// In ko, this message translates to:
  /// **'로그인 필요'**
  String get settingsCloudSignedOut;

  /// No description provided for @settingsSectionApp.
  ///
  /// In ko, this message translates to:
  /// **'앱 설정'**
  String get settingsSectionApp;

  /// No description provided for @settingsLanguage.
  ///
  /// In ko, this message translates to:
  /// **'언어'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageValue.
  ///
  /// In ko, this message translates to:
  /// **'시스템 기본'**
  String get settingsLanguageValue;

  /// No description provided for @languageSystem.
  ///
  /// In ko, this message translates to:
  /// **'시스템 기본'**
  String get languageSystem;

  /// No description provided for @languageKorean.
  ///
  /// In ko, this message translates to:
  /// **'한국어'**
  String get languageKorean;

  /// No description provided for @languageEnglish.
  ///
  /// In ko, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @settingsTheme.
  ///
  /// In ko, this message translates to:
  /// **'테마'**
  String get settingsTheme;

  /// No description provided for @settingsThemeValue.
  ///
  /// In ko, this message translates to:
  /// **'밝게'**
  String get settingsThemeValue;

  /// No description provided for @themeSystem.
  ///
  /// In ko, this message translates to:
  /// **'시스템 기본'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In ko, this message translates to:
  /// **'밝게'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In ko, this message translates to:
  /// **'어둡게'**
  String get themeDark;

  /// No description provided for @settingsSectionInfo.
  ///
  /// In ko, this message translates to:
  /// **'정보'**
  String get settingsSectionInfo;

  /// No description provided for @settingsContact.
  ///
  /// In ko, this message translates to:
  /// **'문의하기'**
  String get settingsContact;

  /// No description provided for @settingsAdvice.
  ///
  /// In ko, this message translates to:
  /// **'훈수두기'**
  String get settingsAdvice;

  /// No description provided for @settingsPrivacyPolicy.
  ///
  /// In ko, this message translates to:
  /// **'개인정보처리방침'**
  String get settingsPrivacyPolicy;

  /// No description provided for @settingsPrivacyFailed.
  ///
  /// In ko, this message translates to:
  /// **'개인정보처리방침을 열지 못했어요. 잠시 후 다시 시도해 주세요.'**
  String get settingsPrivacyFailed;

  /// No description provided for @settingsVersion.
  ///
  /// In ko, this message translates to:
  /// **'버전 정보'**
  String get settingsVersion;

  /// No description provided for @settingsSyncNow.
  ///
  /// In ko, this message translates to:
  /// **'서버 데이터 동기화'**
  String get settingsSyncNow;

  /// No description provided for @settingsSyncNowSubtitle.
  ///
  /// In ko, this message translates to:
  /// **'새로운 레시피가 있는지 확인해요'**
  String get settingsSyncNowSubtitle;

  /// No description provided for @syncRunning.
  ///
  /// In ko, this message translates to:
  /// **'확인 중…'**
  String get syncRunning;

  /// No description provided for @syncUpdated.
  ///
  /// In ko, this message translates to:
  /// **'최신 레시피를 받아왔어요'**
  String get syncUpdated;

  /// No description provided for @syncUpToDate.
  ///
  /// In ko, this message translates to:
  /// **'이미 최신이에요'**
  String get syncUpToDate;

  /// No description provided for @syncFailed.
  ///
  /// In ko, this message translates to:
  /// **'서버에 연결하지 못했어요. 네트워크를 확인해 주세요.'**
  String get syncFailed;

  /// No description provided for @deleteConfirmTitle.
  ///
  /// In ko, this message translates to:
  /// **'삭제할까요?'**
  String get deleteConfirmTitle;

  /// No description provided for @deleteConfirmMessage.
  ///
  /// In ko, this message translates to:
  /// **'{name}을(를) 내 술장에서 지워요. 등록한 사진도 함께 삭제돼요.'**
  String deleteConfirmMessage(String name);

  /// No description provided for @commonDelete.
  ///
  /// In ko, this message translates to:
  /// **'삭제'**
  String get commonDelete;

  /// No description provided for @editPhotoChange.
  ///
  /// In ko, this message translates to:
  /// **'사진 변경'**
  String get editPhotoChange;

  /// No description provided for @editPhotoAdd.
  ///
  /// In ko, this message translates to:
  /// **'사진 추가'**
  String get editPhotoAdd;

  /// No description provided for @editPhotoRemove.
  ///
  /// In ko, this message translates to:
  /// **'사진 제거'**
  String get editPhotoRemove;

  /// No description provided for @photoSourceTitle.
  ///
  /// In ko, this message translates to:
  /// **'사진 추가'**
  String get photoSourceTitle;

  /// No description provided for @photoSourceCamera.
  ///
  /// In ko, this message translates to:
  /// **'사진 촬영'**
  String get photoSourceCamera;

  /// No description provided for @photoSourceGallery.
  ///
  /// In ko, this message translates to:
  /// **'앨범에서 선택'**
  String get photoSourceGallery;

  /// No description provided for @photoCameraDenied.
  ///
  /// In ko, this message translates to:
  /// **'카메라를 사용할 수 없어요. 설정에서 카메라 권한을 켜주세요.'**
  String get photoCameraDenied;

  /// No description provided for @photoGalleryDenied.
  ///
  /// In ko, this message translates to:
  /// **'사진을 불러올 수 없어요. 설정에서 사진 권한을 켜주세요.'**
  String get photoGalleryDenied;

  /// No description provided for @contactTitle.
  ///
  /// In ko, this message translates to:
  /// **'문의하기'**
  String get contactTitle;

  /// No description provided for @contactMessageLabel.
  ///
  /// In ko, this message translates to:
  /// **'어떤 점이 불편하셨나요?'**
  String get contactMessageLabel;

  /// No description provided for @contactMessageHint.
  ///
  /// In ko, this message translates to:
  /// **'건의, 오류 신고, 추가했으면 하는 레시피 등 무엇이든 좋아요.'**
  String get contactMessageHint;

  /// No description provided for @contactEmailLabel.
  ///
  /// In ko, this message translates to:
  /// **'이메일 (선택)'**
  String get contactEmailLabel;

  /// No description provided for @contactEmailHint.
  ///
  /// In ko, this message translates to:
  /// **'답장을 받고 싶으면 적어주세요'**
  String get contactEmailHint;

  /// No description provided for @contactEmailNote.
  ///
  /// In ko, this message translates to:
  /// **'적지 않으셔도 문의는 보낼 수 있어요.'**
  String get contactEmailNote;

  /// No description provided for @contactSend.
  ///
  /// In ko, this message translates to:
  /// **'보내기'**
  String get contactSend;

  /// No description provided for @contactSent.
  ///
  /// In ko, this message translates to:
  /// **'문의를 보냈어요. 읽어보고 반영할게요.'**
  String get contactSent;

  /// No description provided for @contactEmptyMessage.
  ///
  /// In ko, this message translates to:
  /// **'문의 내용을 적어주세요.'**
  String get contactEmptyMessage;

  /// No description provided for @contactInvalidEmail.
  ///
  /// In ko, this message translates to:
  /// **'이메일 주소를 다시 확인해 주세요.'**
  String get contactInvalidEmail;

  /// No description provided for @contactRateLimited.
  ///
  /// In ko, this message translates to:
  /// **'오늘은 더 보낼 수 없어요. 내일 다시 시도해 주세요.'**
  String get contactRateLimited;

  /// No description provided for @contactFailed.
  ///
  /// In ko, this message translates to:
  /// **'문의를 보내지 못했어요. 잠시 후 다시 시도해 주세요.'**
  String get contactFailed;

  /// No description provided for @privacyConsentTitle.
  ///
  /// In ko, this message translates to:
  /// **'개인정보 처리 동의'**
  String get privacyConsentTitle;

  /// No description provided for @privacyCollectionSummary.
  ///
  /// In ko, this message translates to:
  /// **'작성 내용, 임의 기기 ID, 플랫폼, 앱 버전과 선택 입력한 이메일을 접수 처리와 반복 전송 방지를 위해 수집하며 1년간 보관합니다.'**
  String get privacyCollectionSummary;

  /// No description provided for @privacyCollectionConsent.
  ///
  /// In ko, this message translates to:
  /// **'개인정보 수집·이용에 동의합니다 (필수)'**
  String get privacyCollectionConsent;

  /// No description provided for @privacyTransferSummary.
  ///
  /// In ko, this message translates to:
  /// **'위 정보는 전송 시 HTTPS로 Cloudflare, Inc.에 이전되어 미국·싱가포르·일본 등 국외 서버에서 접수 처리와 보관을 위해 1년간 처리됩니다.'**
  String get privacyTransferSummary;

  /// No description provided for @privacyTransferConsent.
  ///
  /// In ko, this message translates to:
  /// **'개인정보 국외 이전에 동의합니다 (필수)'**
  String get privacyTransferConsent;

  /// No description provided for @privacyConsentRefusalNote.
  ///
  /// In ko, this message translates to:
  /// **'동의를 거부할 수 있으나 문의·훈수는 전송할 수 없습니다. 앱의 다른 기능은 그대로 이용할 수 있습니다.'**
  String get privacyConsentRefusalNote;

  /// No description provided for @privacyPolicyOpen.
  ///
  /// In ko, this message translates to:
  /// **'개인정보처리방침 보기'**
  String get privacyPolicyOpen;

  /// No description provided for @privacyConsentRequired.
  ///
  /// In ko, this message translates to:
  /// **'전송하려면 개인정보 수집·이용과 국외 이전에 모두 동의해 주세요.'**
  String get privacyConsentRequired;

  /// No description provided for @adviceTitle.
  ///
  /// In ko, this message translates to:
  /// **'훈수두기'**
  String get adviceTitle;

  /// No description provided for @adviceRecipeLabel.
  ///
  /// In ko, this message translates to:
  /// **'어떤 칵테일에 대한 이야기인가요?'**
  String get adviceRecipeLabel;

  /// No description provided for @adviceRecipeSelect.
  ///
  /// In ko, this message translates to:
  /// **'레시피를 선택해 주세요'**
  String get adviceRecipeSelect;

  /// No description provided for @adviceRecipeSearch.
  ///
  /// In ko, this message translates to:
  /// **'레시피 이름 검색'**
  String get adviceRecipeSearch;

  /// No description provided for @adviceRecipeRequest.
  ///
  /// In ko, this message translates to:
  /// **'레시피 추가 요청'**
  String get adviceRecipeRequest;

  /// No description provided for @adviceMessageLabel.
  ///
  /// In ko, this message translates to:
  /// **'어떤 이야기를 남길까요?'**
  String get adviceMessageLabel;

  /// No description provided for @adviceProblemHint.
  ///
  /// In ko, this message translates to:
  /// **'잘못된 재료나 용량, 만드는 법 등 고칠 내용을 알려주세요.'**
  String get adviceProblemHint;

  /// No description provided for @adviceRequestHint.
  ///
  /// In ko, this message translates to:
  /// **'추가했으면 하는 칵테일과 알고 있는 레시피를 적어주세요.'**
  String get adviceRequestHint;

  /// No description provided for @adviceSend.
  ///
  /// In ko, this message translates to:
  /// **'훈수 보내기'**
  String get adviceSend;

  /// No description provided for @adviceSent.
  ///
  /// In ko, this message translates to:
  /// **'훈수를 보냈어요. 확인하고 반영할게요.'**
  String get adviceSent;

  /// No description provided for @adviceTargetRequired.
  ///
  /// In ko, this message translates to:
  /// **'먼저 레시피를 선택해 주세요.'**
  String get adviceTargetRequired;

  /// No description provided for @adviceEmptyMessage.
  ///
  /// In ko, this message translates to:
  /// **'남길 내용을 적어주세요.'**
  String get adviceEmptyMessage;

  /// No description provided for @adviceRateLimited.
  ///
  /// In ko, this message translates to:
  /// **'오늘은 더 보낼 수 없어요. 내일 다시 시도해 주세요.'**
  String get adviceRateLimited;

  /// No description provided for @adviceFailed.
  ///
  /// In ko, this message translates to:
  /// **'훈수를 보내지 못했어요. 잠시 후 다시 시도해 주세요.'**
  String get adviceFailed;

  /// No description provided for @adviceRecipesFailed.
  ///
  /// In ko, this message translates to:
  /// **'레시피 목록을 불러오지 못했어요.'**
  String get adviceRecipesFailed;

  /// No description provided for @cloudBackupTitle.
  ///
  /// In ko, this message translates to:
  /// **'클라우드 백업'**
  String get cloudBackupTitle;

  /// No description provided for @cloudBackupSignedOutTitle.
  ///
  /// In ko, this message translates to:
  /// **'로그인하고 데이터를 보관하세요'**
  String get cloudBackupSignedOutTitle;

  /// No description provided for @cloudBackupDescription.
  ///
  /// In ko, this message translates to:
  /// **'앱은 로그인 없이 계속 사용할 수 있어요. 로그인하면 내 술장, 좋아요와 직접 등록한 사진을 서버에 백업하고 다른 기기에서 복원할 수 있어요.'**
  String get cloudBackupDescription;

  /// No description provided for @cloudCollectionConsent.
  ///
  /// In ko, this message translates to:
  /// **'계정 식별 정보와 백업 데이터 수집·이용에 동의합니다 (필수)'**
  String get cloudCollectionConsent;

  /// No description provided for @cloudTransferConsent.
  ///
  /// In ko, this message translates to:
  /// **'Cloudflare 국외 서버로의 데이터 이전에 동의합니다 (필수)'**
  String get cloudTransferConsent;

  /// No description provided for @cloudGoogleLogin.
  ///
  /// In ko, this message translates to:
  /// **'Google로 로그인'**
  String get cloudGoogleLogin;

  /// No description provided for @cloudAppleLogin.
  ///
  /// In ko, this message translates to:
  /// **'Apple로 로그인'**
  String get cloudAppleLogin;

  /// No description provided for @cloudGoogleAccount.
  ///
  /// In ko, this message translates to:
  /// **'Google 계정'**
  String get cloudGoogleAccount;

  /// No description provided for @cloudAppleAccount.
  ///
  /// In ko, this message translates to:
  /// **'Apple 계정'**
  String get cloudAppleAccount;

  /// No description provided for @cloudLoggedIn.
  ///
  /// In ko, this message translates to:
  /// **'로그인됨'**
  String get cloudLoggedIn;

  /// No description provided for @cloudLoginComplete.
  ///
  /// In ko, this message translates to:
  /// **'로그인했어요.'**
  String get cloudLoginComplete;

  /// No description provided for @cloudBackupStatus.
  ///
  /// In ko, this message translates to:
  /// **'서버 백업'**
  String get cloudBackupStatus;

  /// No description provided for @cloudCheckingBackup.
  ///
  /// In ko, this message translates to:
  /// **'백업을 확인하고 있어요.'**
  String get cloudCheckingBackup;

  /// No description provided for @cloudNoBackup.
  ///
  /// In ko, this message translates to:
  /// **'저장된 백업이 없어요.'**
  String get cloudNoBackup;

  /// No description provided for @cloudLastBackup.
  ///
  /// In ko, this message translates to:
  /// **'마지막 백업: {date}'**
  String cloudLastBackup(String date);

  /// No description provided for @cloudBackupNow.
  ///
  /// In ko, this message translates to:
  /// **'지금 백업'**
  String get cloudBackupNow;

  /// No description provided for @cloudBackupComplete.
  ///
  /// In ko, this message translates to:
  /// **'사진을 포함한 데이터를 백업했어요.'**
  String get cloudBackupComplete;

  /// No description provided for @cloudRestore.
  ///
  /// In ko, this message translates to:
  /// **'백업에서 복원'**
  String get cloudRestore;

  /// No description provided for @cloudRestoreConfirmTitle.
  ///
  /// In ko, this message translates to:
  /// **'서버 백업으로 복원할까요?'**
  String get cloudRestoreConfirmTitle;

  /// No description provided for @cloudRestoreConfirmMessage.
  ///
  /// In ko, this message translates to:
  /// **'현재 기기의 내 술장, 좋아요와 사진이 서버 백업 내용으로 교체됩니다.'**
  String get cloudRestoreConfirmMessage;

  /// No description provided for @cloudRestoreComplete.
  ///
  /// In ko, this message translates to:
  /// **'서버 백업을 이 기기에 복원했어요.'**
  String get cloudRestoreComplete;

  /// No description provided for @cloudLogout.
  ///
  /// In ko, this message translates to:
  /// **'로그아웃'**
  String get cloudLogout;

  /// No description provided for @cloudDeleteBackup.
  ///
  /// In ko, this message translates to:
  /// **'서버 백업 삭제'**
  String get cloudDeleteBackup;

  /// No description provided for @cloudDeleteBackupConfirmTitle.
  ///
  /// In ko, this message translates to:
  /// **'서버 백업을 삭제할까요?'**
  String get cloudDeleteBackupConfirmTitle;

  /// No description provided for @cloudDeleteBackupConfirmMessage.
  ///
  /// In ko, this message translates to:
  /// **'서버에 저장된 데이터와 사진만 삭제됩니다. 현재 기기의 데이터는 유지됩니다.'**
  String get cloudDeleteBackupConfirmMessage;

  /// No description provided for @cloudDeleteBackupComplete.
  ///
  /// In ko, this message translates to:
  /// **'서버 백업을 삭제했어요.'**
  String get cloudDeleteBackupComplete;

  /// No description provided for @cloudDeleteAccount.
  ///
  /// In ko, this message translates to:
  /// **'계정 및 서버 데이터 삭제'**
  String get cloudDeleteAccount;

  /// No description provided for @cloudDeleteAccountConfirmTitle.
  ///
  /// In ko, this message translates to:
  /// **'계정을 삭제할까요?'**
  String get cloudDeleteAccountConfirmTitle;

  /// No description provided for @cloudDeleteAccountConfirmMessage.
  ///
  /// In ko, this message translates to:
  /// **'로그인 계정 연결과 서버 백업, 사진이 모두 삭제됩니다. 현재 기기의 데이터는 유지됩니다.'**
  String get cloudDeleteAccountConfirmMessage;

  /// No description provided for @cloudDeleteAccountComplete.
  ///
  /// In ko, this message translates to:
  /// **'계정과 서버 데이터를 삭제했어요.'**
  String get cloudDeleteAccountComplete;

  /// No description provided for @cloudAuthNotConfigured.
  ///
  /// In ko, this message translates to:
  /// **'소셜 로그인 설정이 아직 완료되지 않았어요.'**
  String get cloudAuthNotConfigured;

  /// No description provided for @cloudPhotoStorageUnavailable.
  ///
  /// In ko, this message translates to:
  /// **'사진 백업 저장소가 아직 준비되지 않았어요.'**
  String get cloudPhotoStorageUnavailable;

  /// No description provided for @cloudStorageLimitReached.
  ///
  /// In ko, this message translates to:
  /// **'서버 사진 저장 공간이 가득 찼어요. 오래된 백업 사진을 정리한 뒤 다시 시도해 주세요.'**
  String get cloudStorageLimitReached;

  /// No description provided for @cloudSessionExpired.
  ///
  /// In ko, this message translates to:
  /// **'로그인 세션이 만료됐어요. 다시 로그인해 주세요.'**
  String get cloudSessionExpired;

  /// No description provided for @cloudActionFailed.
  ///
  /// In ko, this message translates to:
  /// **'요청을 처리하지 못했어요. 잠시 후 다시 시도해 주세요.'**
  String get cloudActionFailed;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ko'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ko':
      return AppLocalizationsKo();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
