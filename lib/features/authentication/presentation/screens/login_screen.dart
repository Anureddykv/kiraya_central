import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_guards.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/constants/app_assets.dart';
import 'package:kiraya_central/core/constants/app_strings.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/core/utils/validators.dart';
import 'package:kiraya_central/features/authentication/presentation/controllers/auth_controller.dart';
import 'package:kiraya_central/features/authentication/presentation/widgets/social_login_button.dart';
import 'package:kiraya_central/features/profile/presentation/controllers/profile_controller.dart';
import 'package:kiraya_central/shared/widgets/app_button.dart';
import 'package:kiraya_central/shared/widgets/app_loading_indicator.dart';
import 'package:kiraya_central/shared/widgets/app_text_field.dart';
import 'package:kiraya_central/shared/widgets/app_top_notification.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _obscurePassword = true;

  Future<void> _openForgotPasswordDialog(
    BuildContext context,
    AuthController auth,
  ) async {
    final emailController = TextEditingController(text: auth.email.value);
    await showDialog<void>(
      context: context,
      builder: (dialogCtx) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          title: Text('Reset Password', style: AppTextStyles.h2),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Enter your registered email address to receive a password reset link.',
                style: AppTextStyles.muted14,
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: AppStrings.email,
                hint: AppStrings.emailHint,
                initialValue: emailController.text,
                keyboardType: TextInputType.emailAddress,
                onChanged: (v) => emailController.text = v,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: Text('Cancel', style: AppTextStyles.medium14),
            ),
            AppButton(
              label: 'Send Reset Link',
              height: 40,
              onPressed: () async {
                final emailVal = emailController.text.trim();
                if (!Validators.isValidEmail(emailVal)) {
                  showTopNotification(context, 'Please enter a valid email address');
                  return;
                }
                Navigator.of(dialogCtx).pop();
                final success = await auth.sendForgotPassword(emailVal);
                if (!context.mounted) return;
                if (success) {
                  showTopNotification(
                    context,
                    'Password reset link sent to your email.',
                    isError: false,
                  );
                } else if (auth.errorMessage.value != null) {
                  showTopNotification(context, auth.errorMessage.value!);
                }
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = findOrPutController(() => AuthController());
    final profile = findOrPutController(() => ProfileController());

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Obx(
          () => AppLoadingOverlay(
            isLoading: auth.isLoading.value,
            message: 'Signing in...',
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: (constraints.maxHeight - 48)
                          .clamp(0, double.infinity),
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Obx(
                            () => IconButton(
                              padding: EdgeInsets.zero,
                              alignment: Alignment.centerLeft,
                              constraints: const BoxConstraints(
                                  minWidth: 44, minHeight: 44),
                              onPressed: () =>
                                  context.go(RoutePaths.quickListing),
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
                          Image.asset(AppAssets.logoDark, width: 40, height: 40),
                          const SizedBox(height: 16),
                          Text(
                            AppStrings.welcomeBack,
                            style: AppTextStyles.h1.copyWith(height: 36 / 24),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Sign in with your email and password to continue.',
                            style: AppTextStyles.muted14,
                          ),
                          const SizedBox(height: 28),
                          AppTextField(
                            label: AppStrings.email,
                            hint: AppStrings.emailHint,
                            initialValue: auth.email.value,
                            keyboardType: TextInputType.emailAddress,
                            onChanged: auth.setEmail,
                          ),
                          const SizedBox(height: 16),
                          AppTextField(
                            label: 'Password',
                            hint: 'Enter your password',
                            initialValue: auth.password.value,
                            obscureText: _obscurePassword,
                            onChanged: auth.setPassword,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                size: 20,
                                color: AppColors.muted,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
                          ),
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: GestureDetector(
                              onTap: () =>
                                  _openForgotPasswordDialog(context, auth),
                              child: Text(
                                'Forgot password?',
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.ink,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Obx(
                            () => AppButton(
                              label: auth.isLoading.value
                                  ? 'Signing in…'
                                  : 'Login',
                              enabled: !auth.isLoading.value,
                              onPressed: () async {
                                final emailVal = auth.email.value.trim();
                                final passVal = auth.password.value;

                                if (!Validators.isValidEmail(emailVal)) {
                                  showTopNotification(
                                    context,
                                    'Please enter a valid email address',
                                  );
                                  return;
                                }
                                if (passVal.isEmpty) {
                                  showTopNotification(
                                    context,
                                    'Please enter your password',
                                  );
                                  return;
                                }

                                final success = await auth.loginWithEmail(
                                  emailInput: emailVal,
                                  passwordInput: passVal,
                                );
                                if (!context.mounted) return;
                                if (success) {
                                  continueAfterSignIn(context);
                                } else if (auth.errorMessage.value != null) {
                                  showTopNotification(
                                    context,
                                    auth.errorMessage.value!,
                                  );
                                }
                              },
                            ),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(child: Divider(color: AppColors.border)),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 16),
                                child: Text('or', style: AppTextStyles.muted14),
                              ),
                              Expanded(child: Divider(color: AppColors.border)),
                            ],
                          ),
                          const SizedBox(height: 16),
                          SocialLoginButton(
                            label: AppStrings.continueWithGoogle,
                            onPressed: () async {
                              final success = await auth.loginWithGoogle();
                              if (context.mounted) {
                                if (success) {
                                  continueAfterSignIn(context);
                                } else if (auth.errorMessage.value != null) {
                                  showTopNotification(
                                    context,
                                    auth.errorMessage.value!,
                                  );
                                }
                              }
                            },
                          ),
                          const SizedBox(height: 12),
                          Center(
                            child: TextButton(
                              onPressed: () => context.go(RoutePaths.home),
                              child: Text(
                                'Browse as guest',
                                style: AppTextStyles.medium14.copyWith(
                                  color: AppColors.muted,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          const Spacer(),
                          const SizedBox(height: 24),
                          Center(
                            child: GestureDetector(
                              onTap: () => context.go(
                                withNext(context, RoutePaths.createAccount),
                              ),
                              child: Text.rich(
                                TextSpan(
                                  text: AppStrings.newHere,
                                  style: AppTextStyles.muted14,
                                  children: [
                                    TextSpan(
                                      text: AppStrings.createAccount,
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
        ),
      ),
    );
  }
}
