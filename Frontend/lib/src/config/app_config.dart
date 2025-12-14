class AppConfig {
  static const String _developmentUrl = 'http://localhost:8080/api';
  static const String _railwayUrl = 'https://backendapptauli-production.up.railway.app/api';
  
  static const String currentEnvironment = 'railway';
  
  static String get baseUrl {
    return _railwayUrl;
  }
  
  static const String appName = 'Monitorització Urgències';
  static const String appVersion = '1.0.0';
  
  static const Duration httpTimeout = Duration(seconds: 30);
  static const Duration connectionTimeout = Duration(seconds: 10);
} 