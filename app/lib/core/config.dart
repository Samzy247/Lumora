/// Base URL of the Lumora API (the Render service). Set at build time with
/// --dart-define=API_BASE_URL=https://your-service.onrender.com
const apiBaseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://YOUR-SERVICE.onrender.com',
);
