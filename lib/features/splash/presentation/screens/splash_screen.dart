import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/core/constants/app_assets.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/features/authentication/presentation/controllers/auth_controller.dart';
import 'package:kiraya_central/features/splash/presentation/controllers/splash_controller.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late final SplashController _controller;
  late final AuthController _authController;
  late final Future<bool> _sessionRestore;

  @override
  void initState() {
    super.initState();
    _controller = findOrPutController(() => SplashController());
    _authController = findOrPutController(() => AuthController());
    _sessionRestore = _authController.restoreSession();
    _controller.scheduleNavigation(_goNext);
  }

  Future<void> _goNext() async {
    if (!mounted) return;
    final isAuthenticated = await _sessionRestore;
    if (!mounted) return;
    final destination = isAuthenticated
        ? RoutePaths.home
        : _authController.requiresLogin.value
        ? RoutePaths.login
        : RoutePaths.verifiedHomes;
    context.go(destination);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _controller.completeImmediately(_goNext),
      child: Scaffold(
        backgroundColor: AppColors.ink,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(AppAssets.logo, width: 64, height: 64),
              const SizedBox(height: 16),
              Image.asset(AppAssets.wordmark, width: 161, height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
