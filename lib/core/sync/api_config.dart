/// Base URL of the catalog API.
///
/// Dev default targets a locally running `wrangler dev` on port 8787. On the
/// Android emulator, host `localhost` is reachable via `10.0.2.2`. Override at
/// build time with:
///   flutter run --dart-define=API_BASE_URL=https://cocktail-fridge-api.<sub>.workers.dev
class ApiConfig {
  const ApiConfig._();

  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8787',
  );
}
