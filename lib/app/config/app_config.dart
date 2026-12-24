import 'package:flutter/foundation.dart';
import 'package:kiraya_central/app/config/environment.dart';

class AppConfig {
  const AppConfig({
    required this.environment,
    required this.baseUrl,
    required this.appName,
  });

  final AppEnvironment environment;
  final String baseUrl;
  final String appName;

  static AppConfig? _instance;

  static AppConfig get instance {
    _instance ??= _defaultConfig();
    return _instance!;
  }

  static void initialize(AppConfig config) {
    _instance = config;
  }

  static AppConfig _defaultConfig() {
    if (kReleaseMode) {
      return const AppConfig(
        environment: AppEnvironment.production,
        baseUrl: 'https://www.kirayacentral.com',
        appName: 'Kiraya Central',
      );
    } else {
      return AppConfig(
        environment: AppEnvironment.development,
        baseUrl: defaultDebugBaseUrl,
        appName: 'Kiraya Central (Debug)',
      );
    }
  }

  static String get defaultDebugBaseUrl {
    return 'https://kirayacentral.onrender.com';
  }

  static const String renderDebugUrl = 'https://kirayacentral.onrender.com';
  static const String productionUrl = 'https://www.kirayacentral.com';
  static const String googleMapsApiKey = 'AIzaSyD8QhA_Z-KffiE20uSLn3ySjmDqIKweM5I';
  static const String googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
    defaultValue: '116431665165-bqmlnjblkee9pu9pj1d9g5lv4eu958k4.apps.googleusercontent.com',
  );

  /// The same ID, reversed, is the URL scheme in ios/Runner/Info.plist.
  static const String googleIosClientId =
      '116431665165-tut3jg7pavtgim7ui07p3j3fgvkkajhr.apps.googleusercontent.com';

  String get registerUrl => '$baseUrl/api/register';
  String get mobileApiUrl => '$baseUrl/api/mobile/v1';
  String get authLoginUrl => '$baseUrl/api/mobile/v1/auth/login';
  String get authGoogleUrl => '$baseUrl/api/mobile/v1/auth/google';
  String get authRefreshUrl => '$baseUrl/api/mobile/v1/auth/refresh';
  String get authForgotPasswordUrl => '$baseUrl/api/mobile/v1/auth/forgot-password';
  String get listingsUrl => '$baseUrl/api/listings';
  String get propertiesUrl => '$baseUrl/api/mobile/v1/properties';
  String get placesUrl => '$baseUrl/api/places';
  String get optionsUrl => '$baseUrl/api/mobile/v1/options';
}
