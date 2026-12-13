import 'package:flutter/widgets.dart';
import 'package:kiraya_central/app/bindings/app_bindings.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppBindings().dependencies();
}
