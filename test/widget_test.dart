import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:kiraya_central/app/app.dart';
import 'package:kiraya_central/app/router/app_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/core/storage/secure_storage_service.dart';
import 'package:kiraya_central/features/authentication/presentation/controllers/auth_controller.dart';
import 'package:kiraya_central/features/home/presentation/screens/home_screen.dart';
import 'package:kiraya_central/features/splash/presentation/screens/splash_screen.dart';
import 'package:kiraya_central/features/onboarding/presentation/screens/verified_homes_screen.dart';

void main() {
  testWidgets(
    'app starts on splash screen and transitions to verified homes screen',
    (tester) async {
      Get.put<AuthController>(
        AuthController(sessionStorage: _MemorySessionStorage()),
      );
      await tester.pumpWidget(const ProviderScope(child: KirayaCentralApp()));
      expect(find.byType(SplashScreen), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 2));
      expect(find.byType(VerifiedHomesScreen), findsOneWidget);
      Get.reset();
    },
  );

  testWidgets(
    'restored session opens Home without onboarding',
    (tester) async {
      final session = jsonEncode({
        'token': null,
        'user': {
          'id': 'user-1',
          'name': 'Ananya Rao',
          'phone': '+91 98765 43210',
          'email': 'ananya@example.com',
          'role': 'owner',
        },
      });
      Get.put<AuthController>(
        AuthController(
          sessionStorage: _MemorySessionStorage(session: session),
        ),
      );
      appRouter.go(RoutePaths.splash);
      await tester.pumpWidget(const ProviderScope(child: KirayaCentralApp()));
      await tester.pumpAndSettle(const Duration(seconds: 2));
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(VerifiedHomesScreen), findsNothing);
      Get.reset();
    },
  );
}

class _MemorySessionStorage extends SecureStorageService {
  _MemorySessionStorage({this.session});

  final String? session;

  @override
  Future<String?> readAuthSession() async => session;
}
