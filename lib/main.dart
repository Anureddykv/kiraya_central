import 'package:material_ui/material_ui.dart';
// ignore: depend_on_referenced_packages
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:kiraya_central/app/app.dart';
import 'package:kiraya_central/bootstrap.dart';

Future<void> main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  await bootstrap();
  runApp(const KirayaCentralApp());
  FlutterNativeSplash.remove();
}
