import 'package:kiraya_central/app/config/app_config.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens a page of the website, e.g. `/terms`, in the phone's browser.
Future<void> openWebsite(String path) => launchUrl(
      Uri.parse('${AppConfig.productionUrl}$path'),
      mode: LaunchMode.externalApplication,
    );
