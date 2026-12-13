import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/features/authentication/presentation/controllers/auth_controller.dart';
import 'package:kiraya_central/features/authentication/presentation/widgets/otp_input_field.dart';
import 'package:kiraya_central/shared/widgets/app_button.dart';

class PhoneVerificationScreen extends StatelessWidget {
  const PhoneVerificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = findOrPutController(() => AuthController());
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                padding: EdgeInsets.zero,
                alignment: Alignment.centerLeft,
                constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                onPressed: () => context.go(RoutePaths.login),
                icon: const Icon(Icons.chevron_left, size: 22),
              ),
              const SizedBox(height: 24),
              Text('Verify your number', style: AppTextStyles.h1),
              const SizedBox(height: 4),
              Obx(
                () => Text(
                  'We sent a 6-digit code to ${auth.maskedPhone}',
                  style: AppTextStyles.muted14,
                ),
              ),
              const SizedBox(height: 24),
              OtpInputField(onChanged: auth.setOtpCode),
              const SizedBox(height: 8),
              Center(
                child: Text.rich(
                  TextSpan(
                    text: 'Hint: use ',
                    style: AppTextStyles.caption,
                    children: [
                      TextSpan(
                        text: '123456',
                        style: AppTextStyles.caption.copyWith(
                          color: AppColors.ink,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'monospace',
                        ),
                      ),
                      const TextSpan(text: ' to verify'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Obx(
                () => AppButton(
                  label: 'Verify',
                  enabled: auth.isOtpReady,
                  onPressed: auth.isOtpReady
                      ? () {
                          if (auth.verifyOtp()) {
                            context.go(RoutePaths.home);
                          }
                        }
                      : null,
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Obx(() {
                  final secs = auth.resendSeconds.value;
                  return GestureDetector(
                    onTap: secs == 0 ? auth.resendOtp : null,
                    child: Text(
                      secs > 0
                          ? "Didn't receive it?  Resend in ${secs}s"
                          : "Didn't receive it?  Resend code",
                      style: AppTextStyles.muted14.copyWith(
                        color: secs == 0 ? AppColors.ink : AppColors.muted,
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
