import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/constants/app_assets.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/features/authentication/presentation/controllers/auth_controller.dart';
import 'package:kiraya_central/features/authentication/presentation/widgets/phone_input_field.dart';
import 'package:kiraya_central/shared/widgets/app_button.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = findOrPutController(() => AuthController());
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - 48).clamp(0, double.infinity),
                ),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IconButton(
                        padding: EdgeInsets.zero,
                        alignment: Alignment.centerLeft,
                        constraints:
                            const BoxConstraints(minWidth: 44, minHeight: 44),
                        onPressed: () => context.go(RoutePaths.quickListing),
                        icon: const Icon(Icons.chevron_left, size: 22),
                      ),
                      const SizedBox(height: 24),
                      Image.asset(AppAssets.logoDark, width: 40, height: 40),
                      const SizedBox(height: 16),
                      Text('Welcome back',
                          style: AppTextStyles.h1.copyWith(height: 36 / 24)),
                      const SizedBox(height: 4),
                      Text(
                        'Enter your phone number to sign in',
                        style: AppTextStyles.muted14,
                      ),
                      const SizedBox(height: 32),
                      Text('Phone number', style: AppTextStyles.medium14),
                      const SizedBox(height: 8),
                      PhoneInputField(
                        initial: auth.phoneNumber.value,
                        onChanged: auth.setPhoneNumber,
                      ),
                      const SizedBox(height: 16),
                      AppButton(
                        label: 'Get OTP',
                        onPressed: () {
                          auth.requestOtp();
                          context.go(RoutePaths.verifyPhone);
                        },
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          const Expanded(child: Divider(color: AppColors.border)),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text('or', style: AppTextStyles.caption),
                          ),
                          const Expanded(child: Divider(color: AppColors.border)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      AppButton(
                        label: 'Continue with Google',
                        variant: AppButtonVariant.outline,
                        height: 54,
                        onPressed: () {
                          auth.signInWithGoogle();
                          context.go(RoutePaths.home);
                        },
                      ),
                      const Spacer(),
                      const SizedBox(height: 24),
                      Center(
                        child: GestureDetector(
                          onTap: () => context.go(RoutePaths.createAccount),
                          child: Text.rich(
                            TextSpan(
                              text: 'New here? ',
                              style: AppTextStyles.muted14,
                              children: [
                                TextSpan(
                                  text: 'Create account',
                                  style: AppTextStyles.medium14,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
