import 'package:kiraya_central/app/config/app_config.dart';
import 'package:kiraya_central/app/config/environment.dart';

class ProductionConfig {
  ProductionConfig._();

  static const AppConfig config = AppConfig(
    environment: AppEnvironment.production,
    baseUrl: AppConfig.productionUrl,
    appName: 'Kiraya Central',
  );
}
