import 'package:material_ui/material_ui.dart';
import 'package:kiraya_central/app/router/app_router.dart';
import 'package:kiraya_central/app/theme/app_theme.dart';
import 'package:kiraya_central/core/constants/app_strings.dart';

class KirayaCentralApp extends StatelessWidget {
  const KirayaCentralApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: appRouter,
    );
  }
}
