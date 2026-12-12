import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/features/authentication/presentation/widgets/phone_input_field.dart';
import 'package:kiraya_central/shared/widgets/app_button.dart';
import 'package:kiraya_central/shared/widgets/app_text_field.dart';

class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  bool _tenant = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    IconButton(
                      padding: EdgeInsets.zero,
                      alignment: Alignment.centerLeft,
                      constraints:
                          const BoxConstraints(minWidth: 44, minHeight: 44),
                      onPressed: () => context.go(RoutePaths.login),
                      icon: const Icon(Icons.chevron_left, size: 22),
                    ),
                    const SizedBox(height: 24),
                    Text('Create account', style: AppTextStyles.h1.copyWith(height: 36 / 24)),
                    const SizedBox(height: 4),
                    Text('Join Kiraya Central', style: AppTextStyles.muted14),
                    const SizedBox(height: 24),
                    Text('I am a', style: AppTextStyles.medium14),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _RoleChip(
                            label: 'Tenant / Buyer',
                            selected: _tenant,
                            onTap: () => setState(() => _tenant = true),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _RoleChip(
                            label: 'Owner',
                            selected: !_tenant,
                            onTap: () => setState(() => _tenant = false),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const AppTextField(label: 'Full name', hint: 'Your name'),
                    const SizedBox(height: 20),
                    Text('Phone number', style: AppTextStyles.medium14),
                    const SizedBox(height: 8),
                    const PhoneInputField(initial: '98765 43210'),
                    const SizedBox(height: 20),
                    const AppTextField(
                      label: 'Email (optional)',
                      hint: 'you@example.com',
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: AppButton(
                label: 'Create account',
                onPressed: () => context.go(RoutePaths.verifyPhone),
              ),
            ),
          ],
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
