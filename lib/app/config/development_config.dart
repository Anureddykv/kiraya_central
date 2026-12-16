import 'package:kiraya_central/app/config/app_config.dart';
import 'package:kiraya_central/app/config/environment.dart';

class DevelopmentConfig {
  DevelopmentConfig._();

  static AppConfig get config => AppConfig(
        environment: AppEnvironment.development,
        baseUrl: AppConfig.defaultDebugBaseUrl,
        appName: 'Kiraya Central (Debug)',
      );

  static AppConfig get renderConfig => const AppConfig(
        environment: AppEnvironment.staging,
        baseUrl: AppConfig.renderDebugUrl,
        appName: 'Kiraya Central (Render Debug)',
      );
}
