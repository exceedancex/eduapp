import 'package:flutter/foundation.dart';

class AppConfig {
  static const String configuredBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const String webBaseUrl = 'http://localhost:8080';
  static const String androidEmulatorBaseUrl = 'http://10.0.2.2:8080';

  static String get baseUrl {
    if (configuredBaseUrl.isNotEmpty) {
      return configuredBaseUrl;
    }

    return kIsWeb ? webBaseUrl : androidEmulatorBaseUrl;
  }
}
