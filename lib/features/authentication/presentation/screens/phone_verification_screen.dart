import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/constants/app_strings.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/features/authentication/presentation/controllers/auth_controller.dart';
import 'package:kiraya_central/features/authentication/presentation/widgets/otp_input_field.dart';
import 'package:kiraya_central/features/profile/presentation/controllers/profile_controller.dart';
import 'package:kiraya_central/shared/widgets/app_button.dart';

class PhoneVerificationScreen extends StatelessWidget {
  const PhoneVerificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = findOrPutController(() => AuthController());
    final profile = findOrPutController(() => ProfileController());
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Obx(
                () => IconButton(
                  padding: EdgeInsets.zero,
                  alignment: Alignment.centerLeft,
                  constraints:
                      const BoxConstraints(minWidth: 44, minHeight: 44),
                  onPressed: () => context.go(RoutePaths.login),
                  icon: Icon(
                    profile.isAndroidPlatform
                        ? Icons.arrow_back
                        : Icons.chevron_left,
                    size: 22,
                    color: AppColors.muted,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(AppStrings.verifyYourNumber, style: AppTextStyles.h1),
              const SizedBox(height: 4),
              Obx(
                () => Text(
                  '${AppStrings.weSentCodeTo}${auth.maskedPhone}',
                  style: AppTextStyles.muted14,
                ),
              ),
              const SizedBox(height: 24),
              Obx(
                () => OtpInputField(
                  code: auth.otpCode.value,
                  hasError: auth.errorMessage.value != null,
                  onChanged: auth.setOtpCode,
                  enabled: !auth.isLoading.value,
                ),
              ),
              Obx(() {
                final err = auth.errorMessage.value;
                if (err == null) return const SizedBox(height: 8);
                return Padding(
                  padding: const EdgeInsets.only(top: 10, bottom: 6),
                  child: Center(
                    child: Text(
                      err,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.error,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                );
              }),
              Center(
                child: Text.rich(
                  TextSpan(
                    text: AppStrings.hintUse,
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
                      TextSpan(text: AppStrings.toVerify),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Obx(
                () => AppButton(
                  label: AppStrings.verify,
                  enabled: auth.isOtpReady && !auth.isLoading.value,
                  loading: auth.isLoading.value,
                  onPressed: auth.isOtpReady && !auth.isLoading.value
                      ? () async {
                          if (await auth.verifyOtp()) {
                            // ignore: use_build_context_synchronously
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
                    onTap: secs == 0 && !auth.isLoading.value
                        ? auth.resendOtp
                        : null,
                    child: Text.rich(
                      TextSpan(
                        text: AppStrings.didNotReceiveIt,
                        style: AppTextStyles.muted14,
                        children: [
                          TextSpan(
                            text: secs > 0 ? 'Resend in ${secs}s' : AppStrings.resendCode,
                            style: AppTextStyles.medium14.copyWith(
                              color: AppColors.ink,
                            ),
                          ),
                        ],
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
