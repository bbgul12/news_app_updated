abstract final class ApiConfig {
  static const baseUrl = 'https://newsapi.org/v2';

  static const apiKey = String.fromEnvironment(
    'NEWS_API_KEY',
    defaultValue: '2ef53dfc255a4dc3b72ade2390f82dca',
  );

  static const requestTimeout = Duration(seconds: 12);
  static const pageSize = 20;
}
