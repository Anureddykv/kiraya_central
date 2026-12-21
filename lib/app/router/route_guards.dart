import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/features/authentication/presentation/controllers/auth_controller.dart';

bool get isSignedIn =>
    Get.isRegistered<AuthController>() &&
    Get.find<AuthController>().isLoggedIn.value;

/// Sends a signed-out visitor to sign in, and remembers the page they wanted.
String? requireSignIn(BuildContext context, GoRouterState state) =>
    isSignedIn ? null : signInPath(next: state.uri.path);

String signInPath({required String next}) =>
    Uri(path: RoutePaths.login, queryParameters: {'next': next}).toString();

/// [path], keeping the page waiting behind sign-in (login <-> create account).
String withNext(BuildContext context, String path) {
  final next = GoRouterState.of(context).uri.queryParameters['next'];
  return next == null
      ? path
      : Uri(path: path, queryParameters: {'next': next}).toString();
}

/// Home, with the page they were after on top so Back still works.
void continueAfterSignIn(BuildContext context) {
  final next = GoRouterState.of(context).uri.queryParameters['next'];
  final router = GoRouter.of(context);
  router.go(RoutePaths.home);
  if (next != null && next.startsWith('/')) router.push(next);
}
