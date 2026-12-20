import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:kiraya_central/app/bindings/app_bindings.dart';
import 'package:kiraya_central/features/authentication/presentation/controllers/auth_controller.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppBindings().dependencies();
  await Get.find<AuthController>().restoreSession();
}
