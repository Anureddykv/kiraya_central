import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  static TextStyle get _base => GoogleFonts.plusJakartaSans();

  static TextStyle get display => _base.copyWith(
        fontSize: 30,
        fontWeight: FontWeight.w700,
        height: 36 / 30,
        color: AppColors.ink,
      );

  static TextStyle get h1 => _base.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 32 / 24,
        color: AppColors.ink,
      );

  static TextStyle get h2 => _base.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 28 / 18,
        color: AppColors.ink,
      );

  static TextStyle get h3 => _base.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 24 / 16,
        color: AppColors.ink,
      );

  static TextStyle get title => _base.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 22.5 / 15,
        color: AppColors.ink,
      );

  static TextStyle get body => _base.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 26 / 16,
        color: AppColors.muted,
      );

  static TextStyle get body14 => _base.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 20 / 14,
        color: AppColors.ink,
      );

  static TextStyle get muted14 => body14.copyWith(color: AppColors.muted);

  static TextStyle get medium14 => _base.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 20 / 14,
        color: AppColors.ink,
      );

  static TextStyle get semi16 => _base.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 24 / 16,
        color: AppColors.surface,
      );

  static TextStyle get caption => _base.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 16 / 12,
        color: AppColors.muted,
      );

  static TextStyle get tab => _base.copyWith(
        fontSize: 10,
        fontWeight: FontWeight.w500,
        height: 15 / 10,
      );

  static TextStyle get serviceLabel => _base.copyWith(
        fontSize: 10,
        fontWeight: FontWeight.w500,
        height: 12.5 / 10,
        color: AppColors.muted,
      );
}
