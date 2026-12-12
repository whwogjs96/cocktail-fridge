// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Suljanggo';

  @override
  String get bootstrapLoading => 'Getting Suljanggo ready';

  @override
  String get bootstrapFailedTitle => 'Couldn\'t start the app';

  @override
  String get bootstrapFailedMessage =>
      'Please try again shortly. If the problem continues, close the app completely and open it again.';

  @override
  String get bootstrapRetry => 'Try again';

  @override
  String get tabRecipes => 'Recipes';

  @override
  String get tabFavorites => 'Favorites';

  @override
  String get tabMyBar => 'My Bar';

  @override
  String get tooltipSearch => 'Search';

  @override
  String get tooltipFavorite => 'Favorite';

  @override
  String get tooltipSettings => 'Settings';

  @override
  String get tooltipSort => 'Sort';

  @override
  String get sortByName => 'By name';

  @override
  String get sortByOwned => 'By owned ingredients';

  @override
  String get sortByAbvDesc => 'Highest ABV';

  @override
  String get sortByAbvAsc => 'Lowest ABV';

  @override
  String get recipesHeadline => 'Find the cocktail you want';

  @override
  String get recipesSummary => '1 ready now · 2 need just a little more';

  @override
  String recipesSummaryCount(int ready, int almost) {
    return '$ready ready now · $almost almost ready';
  }

  @override
  String get recipesEmpty => 'No recipes match this filter';

  @override
  String get recipeIngredientsTitle => 'Ingredients';

  @override
  String get recipeStepsTitle => 'How to make';

  @override
  String get badgeReadyNow => 'Ready now';

  @override
  String badgeAlmostReady(int count) {
    return 'Just $count more to go';
  }

  @override
  String get difficultyEasy => 'Easy';

  @override
  String get difficultyMedium => 'Medium';

  @override
  String get difficultyHard => 'Hard';

  @override
  String abvLabel(String abv) {
    return '$abv%';
  }

  @override
  String get filterAll => 'All';

  @override
  String get filterReadyNow => 'Ready now';

  @override
  String get filterAlmostReady => 'Almost ready';

  @override
  String get ownedIngredients => 'On hand';

  @override
  String get missingIngredients => 'Need to buy';

  @override
  String get none => 'None';

  @override
  String get recipeWhiskeyHighball => 'Whiskey Highball';

  @override
  String get recipeWhiskeyHighballMessage =>
      'You only need tonic water to make this';

  @override
  String get recipeGinTonic => 'Gin and Tonic';

  @override
  String get recipeGinTonicMessage => 'You can make this right now';

  @override
  String get recipeKahluaMilk => 'Kahlua Milk';

  @override
  String get recipeKahluaMilkMessage => 'Just buy milk for a smooth drink';

  @override
  String get ingredientWhiskey => 'Whiskey';

  @override
  String get ingredientLemon => 'Lemon';

  @override
  String get ingredientTonicWater => 'Tonic water';

  @override
  String get ingredientGin => 'Gin';

  @override
  String get ingredientLime => 'Lime';

  @override
  String get ingredientKahlua => 'Kahlua';

  @override
  String get ingredientMilk => 'Milk';

  @override
  String get favoritesHeadline => 'Waiting to be made';

  @override
  String get favoritesDescription =>
      'Check saved recipes against what is in your bar.';

  @override
  String get favoritesEmptyTitle => 'No saved recipes yet';

  @override
  String get favoritesEmptyDescription =>
      'Save cocktails you like and they will show up here.';

  @override
  String get myBarHeadline => 'Ingredients at home';

  @override
  String get myBarDescription =>
      'Save liquor and mixers to see recipes you can make.';

  @override
  String get addIngredient => 'Add ingredient';

  @override
  String get ownedLiquorSection => 'Liquor on hand';

  @override
  String get mixerSection => 'Mixers · extras';

  @override
  String get myBarLiquorEmpty => 'No liquor yet. Add what you have at home.';

  @override
  String get myBarMixerEmpty =>
      'Adding mixers like tonic or juice unlocks more recipes.';

  @override
  String get summaryLiquorLabel => 'Liquor';

  @override
  String get summaryMixerLabel => 'Extras';

  @override
  String liquorCategoryAbv(String category, String abv) {
    return '$category · $abv%';
  }

  @override
  String get deleteIngredient => 'Delete ingredient';

  @override
  String get addIngredientTitle => 'Add ingredient';

  @override
  String get addSearchHint => 'Search ingredients';

  @override
  String get addFilterAll => 'All';

  @override
  String get addFilterLiquor => 'Liquor';

  @override
  String get addFilterMixer => 'Extras';

  @override
  String get addManualEntry => 'Add manually';

  @override
  String get addManualEntrySubtitle => 'Not in the list';

  @override
  String addSheetTitle(String name) {
    return 'Add $name';
  }

  @override
  String get addPhotoOptional => 'Add photo (optional)';

  @override
  String get photoSaveFailed =>
      'Could not save the photo. Please choose it again.';

  @override
  String get addProductNameOptional => 'Product name (optional)';

  @override
  String get addAbvOptional => 'ABV (%) (optional)';

  @override
  String get addSubmit => 'Add';

  @override
  String addedSnack(String name) {
    return '$name added';
  }

  @override
  String get addAllOwnedEmpty => 'You already have every ingredient available';

  @override
  String get editIngredient => 'Edit';

  @override
  String get editLiquorTitle => 'Edit bottle info';

  @override
  String get editProductNameLabel => 'Product name';

  @override
  String get editProductNameHint => 'e.g. Seagram\'s Gin';

  @override
  String get editAbvLabel => 'ABV (%)';

  @override
  String get editAbvHint => 'e.g. 40';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get liquorDetailInfoTitle => 'Bottle info';

  @override
  String get liquorDetailCategoryLabel => 'Type';

  @override
  String get liquorDetailAbvLabel => 'ABV';

  @override
  String get liquorDetailRecipesTitle => 'You can make these';

  @override
  String liquorDetailRecipesSummary(int ready, int total) {
    return '$ready ready now · $total related recipes';
  }

  @override
  String get liquorDetailRecipesEmpty =>
      'No recommended recipes for this bottle yet';

  @override
  String get liquorDetailCategoryDescLabel => 'About this type';

  @override
  String get categoryDescSpirit =>
      'A high-proof distilled base liquor, often used as a cocktail base.';

  @override
  String get categoryDescLiqueur =>
      'A sweet, aromatic spirit flavored with fruit or herbs, used to add taste and aroma.';

  @override
  String get categoryDescVermouth =>
      'A fortified wine flavored with herbs and spices, often used in drinks like Martinis and Manhattans.';

  @override
  String get categoryDescBitters =>
      'A concentrated ingredient used in small amounts to add aroma and bitterness.';

  @override
  String get categoryDescWine =>
      'Wine or sparkling wine used to add acidity, aroma, and body to cocktails.';

  @override
  String get categoryDescMixer =>
      'A non-alcoholic mixer like soda used to top up a drink.';

  @override
  String get categoryDescCitrus =>
      'Citrus like lemon or lime that adds brightness and acidity.';

  @override
  String get categoryDescJuice =>
      'Fruit juice that adds sweetness and fruity flavor.';

  @override
  String get categoryDescSyrup => 'A syrup used to balance sweetness.';

  @override
  String get categoryDescDairy =>
      'Dairy like milk or cream that adds a smooth texture.';

  @override
  String get categoryDescTeaCoffee =>
      'Coffee or tea used to add aroma, bitterness, and depth.';

  @override
  String get categoryDescSpice =>
      'Spices and seasonings like salt, cinnamon, or nutmeg that sharpen the flavor.';

  @override
  String get categoryDescFruit =>
      'Fruit ingredients like cherries, olives, or pineapple that add flavor or texture.';

  @override
  String get categoryDescGarnish =>
      'A garnish that decorates the glass or adds aroma.';

  @override
  String get categoryDescOther => 'Another type of ingredient.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSectionData => 'Data';

  @override
  String get settingsSyncStatus => 'Sync status';

  @override
  String get settingsSyncStatusValue => 'Stored locally only';

  @override
  String get settingsCloudBackup => 'Cloud backup';

  @override
  String get settingsCloudBackupSubtitle =>
      'Save My Bar, favorites, and photos to your account';

  @override
  String get settingsCloudSignedOut => 'Sign in';

  @override
  String get settingsSectionApp => 'App settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageValue => 'System default';

  @override
  String get languageSystem => 'System default';

  @override
  String get languageKorean => '한국어';

  @override
  String get languageEnglish => 'English';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeValue => 'Light';

  @override
  String get themeSystem => 'System default';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsSectionInfo => 'About';

  @override
  String get settingsContact => 'Contact us';

  @override
  String get settingsAdvice => 'Recipe feedback';

  @override
  String get settingsPrivacyPolicy => 'Privacy policy';

  @override
  String get settingsPrivacyFailed =>
      'Couldn\'t open the privacy policy. Please try again shortly.';

  @override
  String get settingsVersion => 'Version';

  @override
  String get settingsSyncNow => 'Sync server data';

  @override
  String get settingsSyncNowSubtitle => 'Check for new recipes';

  @override
  String get syncRunning => 'Checking…';

  @override
  String get syncUpdated => 'New recipes downloaded';

  @override
  String get syncUpToDate => 'Already up to date';

  @override
  String get syncFailed => 'Couldn\'t reach the server. Check your connection.';

  @override
  String get deleteConfirmTitle => 'Delete this?';

  @override
  String deleteConfirmMessage(String name) {
    return '$name will be removed from My Bar, along with its photo.';
  }

  @override
  String get commonDelete => 'Delete';

  @override
  String get editPhotoChange => 'Change photo';

  @override
  String get editPhotoAdd => 'Add photo';

  @override
  String get editPhotoRemove => 'Remove photo';

  @override
  String get photoSourceTitle => 'Add photo';

  @override
  String get photoSourceCamera => 'Take a photo';

  @override
  String get photoSourceGallery => 'Choose from album';

  @override
  String get photoCameraDenied =>
      'Can\'t use the camera. Turn on camera access in Settings.';

  @override
  String get photoGalleryDenied =>
      'Can\'t load photos. Turn on photo access in Settings.';

  @override
  String get contactTitle => 'Contact us';

  @override
  String get contactMessageLabel => 'What went wrong?';

  @override
  String get contactMessageHint =>
      'Suggestions, bug reports, recipes you\'d like added — anything.';

  @override
  String get contactEmailLabel => 'Email (optional)';

  @override
  String get contactEmailHint => 'Add it if you\'d like a reply';

  @override
  String get contactEmailNote => 'You can send without it.';

  @override
  String get contactSend => 'Send';

  @override
  String get contactSent => 'Thanks — we\'ll read it.';

  @override
  String get contactEmptyMessage => 'Please write your message.';

  @override
  String get contactInvalidEmail => 'Please check the email address.';

  @override
  String get contactRateLimited =>
      'You\'ve reached today\'s limit. Please try again tomorrow.';

  @override
  String get contactFailed => 'Couldn\'t send. Please try again shortly.';

  @override
  String get privacyConsentTitle => 'Privacy consent';

  @override
  String get privacyCollectionSummary =>
      'We collect your message, a random device ID, platform, app version, and optional email to process your submission and prevent repeated sending. We retain it for one year.';

  @override
  String get privacyCollectionConsent =>
      'I agree to the collection and use of my data (Required)';

  @override
  String get privacyTransferSummary =>
      'When you send, this data is transferred over HTTPS to Cloudflare, Inc. and processed for submission handling and storage for one year on servers outside your country, including the United States, Singapore, and Japan.';

  @override
  String get privacyTransferConsent =>
      'I agree to the overseas transfer of my data (Required)';

  @override
  String get privacyConsentRefusalNote =>
      'You may decline, but you won\'t be able to send the submission. All other app features remain available.';

  @override
  String get privacyPolicyOpen => 'View privacy policy';

  @override
  String get privacyConsentRequired =>
      'Agree to both data collection and overseas transfer before sending.';

  @override
  String get adviceTitle => 'Recipe feedback';

  @override
  String get adviceRecipeLabel => 'Which cocktail is this about?';

  @override
  String get adviceRecipeSelect => 'Select a recipe';

  @override
  String get adviceRecipeSearch => 'Search recipes';

  @override
  String get adviceRecipeRequest => 'Request a new recipe';

  @override
  String get adviceMessageLabel => 'What would you like to tell us?';

  @override
  String get adviceProblemHint =>
      'Tell us about incorrect ingredients, amounts, or steps.';

  @override
  String get adviceRequestHint =>
      'Name the cocktail you\'d like added and share the recipe if you know it.';

  @override
  String get adviceSend => 'Send feedback';

  @override
  String get adviceSent => 'Thanks. We\'ll review your recipe feedback.';

  @override
  String get adviceTargetRequired => 'Select a recipe first.';

  @override
  String get adviceEmptyMessage => 'Please write your feedback.';

  @override
  String get adviceRateLimited =>
      'You\'ve reached today\'s limit. Please try again tomorrow.';

  @override
  String get adviceFailed =>
      'Couldn\'t send your recipe feedback. Please try again shortly.';

  @override
  String get adviceRecipesFailed => 'Couldn\'t load the recipe list.';

  @override
  String get cloudBackupTitle => 'Cloud backup';

  @override
  String get cloudBackupSignedOutTitle => 'Sign in to keep your data safe';

  @override
  String get cloudBackupDescription =>
      'You can keep using the app without signing in. Sign in to back up My Bar, favorites, and your photos, then restore them on another device.';

  @override
  String get cloudCollectionConsent =>
      'I agree to the collection and use of account identifiers and backup data (Required)';

  @override
  String get cloudTransferConsent =>
      'I agree to overseas transfer to Cloudflare servers (Required)';

  @override
  String get cloudGoogleLogin => 'Continue with Google';

  @override
  String get cloudAppleLogin => 'Continue with Apple';

  @override
  String get cloudGoogleAccount => 'Google account';

  @override
  String get cloudAppleAccount => 'Apple account';

  @override
  String get cloudLoggedIn => 'Signed in';

  @override
  String get cloudLoginComplete => 'You\'re signed in.';

  @override
  String get cloudBackupStatus => 'Server backup';

  @override
  String get cloudCheckingBackup => 'Checking your backup…';

  @override
  String get cloudNoBackup => 'No backup saved yet.';

  @override
  String cloudLastBackup(String date) {
    return 'Last backup: $date';
  }

  @override
  String get cloudBackupNow => 'Back up now';

  @override
  String get cloudBackupComplete => 'Your data and photos are backed up.';

  @override
  String get cloudRestore => 'Restore from backup';

  @override
  String get cloudRestoreConfirmTitle => 'Restore the server backup?';

  @override
  String get cloudRestoreConfirmMessage =>
      'My Bar, favorites, and photos on this device will be replaced with the server backup.';

  @override
  String get cloudRestoreComplete =>
      'The server backup was restored to this device.';

  @override
  String get cloudLogout => 'Sign out';

  @override
  String get cloudDeleteBackup => 'Delete server backup';

  @override
  String get cloudDeleteBackupConfirmTitle => 'Delete the server backup?';

  @override
  String get cloudDeleteBackupConfirmMessage =>
      'Only the data and photos stored on the server will be deleted. Data on this device will remain.';

  @override
  String get cloudDeleteBackupComplete => 'The server backup was deleted.';

  @override
  String get cloudDeleteAccount => 'Delete account and server data';

  @override
  String get cloudDeleteAccountConfirmTitle => 'Delete your account?';

  @override
  String get cloudDeleteAccountConfirmMessage =>
      'Your account link, server backup, and uploaded photos will be deleted. Data on this device will remain.';

  @override
  String get cloudDeleteAccountComplete =>
      'Your account and server data were deleted.';

  @override
  String get cloudAuthNotConfigured =>
      'Social sign-in has not been configured yet.';

  @override
  String get cloudPhotoStorageUnavailable =>
      'Photo backup storage is not ready yet.';

  @override
  String get cloudStorageLimitReached =>
      'Server photo storage is full. Please try again after older backup photos have been cleaned up.';

  @override
  String get cloudSessionExpired =>
      'Your session expired. Please sign in again.';

  @override
  String get cloudActionFailed =>
      'Couldn\'t complete the request. Please try again shortly.';
}
