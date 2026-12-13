import 'package:flutter/material.dart';
import 'package:kiraya_central/app/app.dart';
import 'package:kiraya_central/bootstrap.dart';

Future<void> main() async {
  await bootstrap();
  runApp(const KirayaCentralApp());
}
