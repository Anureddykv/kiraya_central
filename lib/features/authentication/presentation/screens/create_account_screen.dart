import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_guards.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/constants/app_strings.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/core/utils/validators.dart';
import 'package:kiraya_central/features/authentication/domain/entities/user.dart';
import 'package:kiraya_central/features/authentication/presentation/controllers/auth_controller.dart';
import 'package:kiraya_central/features/profile/presentation/controllers/profile_controller.dart';
import 'package:kiraya_central/shared/widgets/app_button.dart';
import 'package:kiraya_central/shared/widgets/app_loading_indicator.dart';
import 'package:kiraya_central/shared/widgets/app_text_field.dart';
import 'package:kiraya_central/shared/widgets/app_top_notification.dart';

class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  bool _obscurePassword = true;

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
            message: 'Creating account...',
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Obx(
                          () => IconButton(
                            padding: EdgeInsets.zero,
                            alignment: Alignment.centerLeft,
                            constraints:
                                const BoxConstraints(minWidth: 44, minHeight: 44),
                            onPressed: () => context.go(withNext(context, RoutePaths.login)),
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
                        Text(
                          AppStrings.createAccount,
                          style: AppTextStyles.h1.copyWith(height: 36 / 24),
                        ),
                        const SizedBox(height: 4),
                        Text(AppStrings.joinKirayaCentral, style: AppTextStyles.muted14),
                        const SizedBox(height: 24),
                        Text(AppStrings.iAmA, style: AppTextStyles.medium14),
                        const SizedBox(height: 8),
                        Obx(() {
                          final isTenant =
                              auth.selectedRole.value == UserRole.tenantOrBuyer;
                          return Row(
                            children: [
                              Expanded(
                                child: _RoleChip(
                                  label: AppStrings.tenantOrBuyer,
                                  selected: isTenant,
                                  onTap: () => auth.setRole(UserRole.tenantOrBuyer),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _RoleChip(
                                  label: AppStrings.owner,
                                  selected: !isTenant,
                                  onTap: () => auth.setRole(UserRole.owner),
                                ),
                              ),
                            ],
                          );
                        }),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: AppTextField(
                                label: 'First Name',
                                hint: 'Enter first name',
                                initialValue: auth.firstName.value,
                                onChanged: auth.setFirstName,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: AppTextField(
                                label: 'Last Name',
                                hint: 'Enter last name',
                                initialValue: auth.lastName.value,
                                onChanged: auth.setLastName,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        AppTextField(
                          label: AppStrings.email,
                          hint: AppStrings.emailHint,
                          initialValue: auth.email.value,
                          keyboardType: TextInputType.emailAddress,
                          onChanged: auth.setEmail,
                        ),
                        const SizedBox(height: 20),
                        AppTextField(
                          label: 'Password',
                          hint: 'Min 8 chars (letters, numbers & symbols)',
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
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    border: Border(top: BorderSide(color: AppColors.border)),
                  ),
                  child: Obx(
                    () => AppButton(
                      label: auth.isLoading.value ? 'Creating account…' : AppStrings.createAccount,
                      enabled: !auth.isLoading.value,
                      onPressed: () async {
                        final fName = auth.firstName.value.trim();
                        final lName = auth.lastName.value.trim();
                        final emailVal = auth.email.value.trim();
                        final passVal = auth.password.value;

                        if (fName.isEmpty) {
                          showTopNotification(context, 'Please enter your first name');
                          return;
                        }
                        if (lName.isEmpty) {
                          showTopNotification(context, 'Please enter your last name');
                          return;
                        }
                        if (!Validators.isValidEmail(emailVal)) {
                          showTopNotification(context, 'Please enter a valid email address');
                          return;
                        }
                        final passError = Validators.validatePassword(passVal);
                        if (passError != null) {
                          showTopNotification(context, passError);
                          return;
                        }

                        final success = await auth.registerAccount();
                        if (!context.mounted) return;
                        if (success) {
                          continueAfterSignIn(context);
                        } else if (auth.errorMessage.value != null) {
                          showTopNotification(context, auth.errorMessage.value!);
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleChip extends StatelessWidget {
  const _RoleChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.ink : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: selected ? AppColors.ink : AppColors.border,
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.medium14.copyWith(
            color: selected ? AppColors.surface : AppColors.muted,
          ),
        ),
      ),
    );
  }
}
