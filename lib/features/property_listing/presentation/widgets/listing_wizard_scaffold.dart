import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/features/profile/presentation/controllers/profile_controller.dart';
import 'package:kiraya_central/features/property_listing/presentation/controllers/property_listing_controller.dart';
import 'package:kiraya_central/shared/widgets/app_button.dart';
import 'package:kiraya_central/shared/widgets/app_loading_indicator.dart';
import 'package:kiraya_central/shared/widgets/app_top_notification.dart';

class ListingWizardScaffold extends StatelessWidget {
  const ListingWizardScaffold({
    super.key,
    required this.step,
    required this.stepLabel,
    required this.title,
    required this.child,
    required this.onContinue,
    this.continueLabel = 'Continue',
  });

  final int step;
  final String stepLabel;
  final String title;
  final Widget child;
  final VoidCallback onContinue;
  final String continueLabel;

  @override
  Widget build(BuildContext context) {
    final profile = findOrPutController(() => ProfileController());
    final listing = findOrPutController(() => PropertyListingController());
    return Obx(
      () => AppLoadingOverlay(
        isLoading: listing.isSubmitting.value,
        message: listing.editing.value != null ? 'Saving changes...' : 'Publishing listing...',
        child: PopScope(
          // Leaving the first step leaves the edit; later steps only go back one.
          // Nobody leaves while it is being sent: they would miss how it ended.
          canPop: !listing.isSubmitting.value && step > 1,
          onPopInvokedWithResult: (popped, _) async {
            if (popped || step > 1 || listing.isSubmitting.value) return;
            final leave =
                listing.editing.value == null ||
                !listing.hasChanges ||
                await _confirmDiscard(context);
            if (!leave || !context.mounted) return;
            listing.stopEditing();
            context.pop();
          },
          child: Scaffold(
            backgroundColor: AppColors.background,
            body: Column(
              children: [
                Container(
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    border: Border(bottom: BorderSide(color: AppColors.border)),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(8, 8, 12, 10),
                      child: Row(
                        children: [
                          Obx(() {
                            final isAndroid = profile.isAndroidPlatform;
                            final icon = step == 1
                                ? Icons.close
                                : (isAndroid
                                      ? Icons.arrow_back
                                      : Icons.chevron_left);
                            return IconButton(
                              onPressed: () {
                                listing.validationError.value = null;
                                Navigator.of(context).maybePop();
                              },
                              icon: Icon(icon, color: AppColors.ink),
                            );
                          }),
                          Expanded(
                            child: Column(
                              children: [
                                Row(
                                  children: List.generate(6, (i) {
                                    return Expanded(
                                      child: Container(
                                        height: 4,
                                        margin: EdgeInsets.only(
                                          right: i == 5 ? 0 : 4,
                                        ),
                                        decoration: BoxDecoration(
                                          color: i < step
                                              ? AppColors.ink
                                              : AppColors.border,
                                          borderRadius: BorderRadius.circular(99),
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                                const SizedBox(height: 6),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    'Step $step of 6 · $stepLabel',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.caption,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Obx(
                            () => listing.editing.value != null
                                ? TextButton(
                                    onPressed: listing.isSubmitting.value
                                        ? null
                                        : () => saveEdits(context),
                                    child: Text(
                                      'Save',
                                      style: AppTextStyles.medium14,
                                    ),
                                  )
                                : TextButton(
                                    onPressed: () async {
                                      final saved = await listing.saveDraft();
                                      if (!context.mounted) return;
                                      showTopNotification(
                                        context,
                                        saved ? 'Draft saved on this phone' : 'This phone could not save the draft',
                                        isError: !saved,
                                      );
                                    },
                                    child: Text(
                                      'Save draft',
                                      style: AppTextStyles.muted14,
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                    children: [
                      Text(title, style: AppTextStyles.h2),
                      const SizedBox(height: 20),
                      child,
                    ],
                  ),
                ),
                Container(
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    border: Border(top: BorderSide(color: AppColors.border)),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                      child: Obx(() {
                        final problem = listing.validationError.value;
                        final busy = listing.isSubmitting.value;
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (problem != null)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Text(
                                  problem,
                                  textAlign: TextAlign.center,
                                  style: AppTextStyles.caption.copyWith(
                                    color: AppColors.error,
                                  ),
                                ),
                              ),
                            AppButton(
                              label: !busy
                                  ? continueLabel
                                  : listing.editing.value != null
                                  ? 'Saving…'
                                  : 'Publishing…',
                              enabled: !busy,
                              onPressed: () {
                                FocusScope.of(context).unfocus();
                                onContinue();
                              },
                            ),
                          ],
                        );
                      }),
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

  /// Saves the edit from whichever step it is on, then goes back to the profile.
  static Future<void> saveEdits(BuildContext context) async {
    FocusScope.of(context).unfocus();
    final done = await findOrPutController(() => PropertyListingController())
        .saveEdits();
    if (done == null || !context.mounted) return;
    showTopNotification(context, done.message, isError: !done.complete);
    context.go(RoutePaths.userProfile);
  }

  static Future<bool> _confirmDiscard(BuildContext context) async =>
      await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: const Text('Leave without saving?'),
          content: const Text('Your changes to this listing will be lost.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialog).pop(false),
              child: const Text('Keep editing'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialog).pop(true),
              child: const Text(
                'Leave',
                style: TextStyle(color: AppColors.error),
              ),
            ),
          ],
        ),
      ) ??
      false;
}

class SelectChip extends StatelessWidget {
  const SelectChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.isPill = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool isPill;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isPill ? 16 : 10,
          vertical: isPill ? 10 : 12,
        ),
        decoration: BoxDecoration(
          color: selected ? AppColors.ink : AppColors.surface,
          borderRadius: BorderRadius.circular(
            isPill ? AppRadius.full : AppRadius.md,
          ),
          border: Border.all(
            color: selected ? AppColors.ink : AppColors.border,
          ),
        ),
        child: Center(
          widthFactor: 1,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              style: AppTextStyles.medium14.copyWith(
                color: selected ? AppColors.surface : AppColors.muted,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
