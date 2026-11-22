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

  static Uri get privacyPolicyUri => Uri.parse('$baseUrl/privacy');
}
