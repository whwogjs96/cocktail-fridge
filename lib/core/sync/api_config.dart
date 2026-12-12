/// Base URL of the catalog API.
///
/// Production is used by default. Override for local development with:
///   flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8787
class ApiConfig {
  const ApiConfig._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://cocktail-fridge-api.whwogjs96.workers.dev',
  );

  /// Web OAuth client used as the audience of Google ID tokens.
  static const String googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue:
        '927791674780-06npl35of8kebl1j5bo32g81n9b5j9pb.apps.googleusercontent.com',
  );

  /// iOS OAuth client. Android identifies the app with package name + SHA.
  static const String googleIosClientId = String.fromEnvironment(
    'GOOGLE_IOS_CLIENT_ID',
  );

  static Uri get privacyPolicyUri => Uri.parse('$baseUrl/privacy');
}
