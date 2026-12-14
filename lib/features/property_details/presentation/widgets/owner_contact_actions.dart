import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/constants/app_strings.dart';
import 'package:kiraya_central/shared/widgets/app_button.dart';

class OwnerContactActions extends StatelessWidget {
  const OwnerContactActions({
    super.key,
    required this.isVisitScheduled,
    required this.onCall,
    required this.onWhatsApp,
    required this.onSchedule,
  });

  final bool isVisitScheduled;
  final VoidCallback onCall;
  final VoidCallback onWhatsApp;
  final VoidCallback onSchedule;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: AppButton(
              label: AppStrings.call,
              variant: AppButtonVariant.outline,
              icon: Icons.phone_outlined,
              iconSize: 16,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              height: 48,
              onPressed: onCall,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 5,
            child: AppButton(
              label: AppStrings.whatsApp,
              variant: AppButtonVariant.outline,
              icon: Icons.chat_bubble_outline,
              iconSize: 16,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              height: 48,
              onPressed: onWhatsApp,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 5,
            child: AppButton(
              label: isVisitScheduled ? 'Requested' : AppStrings.schedule,
              icon: Icons.calendar_today_outlined,
              iconSize: 16,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              labelStyle: AppTextStyles.medium14.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.surface,
              ),
              height: 48,
              onPressed: onSchedule,
            ),
          ),
        ],
      ),
    );
  }
}
