/// Compile-time configuration injected via --dart-define.
/// Example:
/// flutter run -d windows --dart-define=USE_MOCK=false --dart-define=API_BASE_URL=https://my-backend.onrender.com
const String apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://schemefinder-api.onrender.com',
);

const bool useMock = bool.fromEnvironment(
  'USE_MOCK',
  defaultValue: false,
);