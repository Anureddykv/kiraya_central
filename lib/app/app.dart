import 'package:flutter/material.dart';
import 'package:kiraya_central/app/router/app_router.dart';
import 'package:kiraya_central/app/theme/app_theme.dart';

class KirayaCentralApp extends StatelessWidget {
  const KirayaCentralApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Kiraya Central',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: appRouter,
    );
  }
}