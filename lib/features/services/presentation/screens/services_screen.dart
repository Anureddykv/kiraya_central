import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/constants/app_strings.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/features/services/presentation/controllers/services_controller.dart';
import 'package:kiraya_central/shared/widgets/app_bottom_navigation.dart';

class ServicesScreen extends StatelessWidget {
  const ServicesScreen({super.key});

  static final items = [
    (
      AppStrings.propertyManagement,
      AppStrings.propertyManagementDesc,
    ),
    (
      AppStrings.tenantFinding,
      AppStrings.tenantFindingDesc,
    ),
    (
      AppStrings.tenantVerification,
      AppStrings.tenantVerificationDesc,
    ),
    (
      AppStrings.rentalAgreementsTitle,
      AppStrings.rentalAgreementsDesc,
    ),
    (
      AppStrings.rentCollection,
      AppStrings.rentCollectionDesc,
    ),
    (
      AppStrings.maintenance,
      AppStrings.maintenanceDesc,
    ),
    (
      AppStrings.inspections,
      AppStrings.inspectionsDesc,
    ),
    (
      AppStrings.nriPropertyManagement,
      AppStrings.nriPropertyManagementDesc,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final services = findOrPutController(() => ServicesController());
    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: const PlatformPostFab(),
      bottomNavigationBar: const AppBottomNavigation(current: AppTab.home),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
          children: [
            Text(AppStrings.ourServices, style: AppTextStyles.display.copyWith(fontSize: 24)),
            const SizedBox(height: 16),
            _ServiceTile(
              title: AppStrings.rentEstimate,
              body: AppStrings.rentEstimateDesc,
              onTap: () => context.push(RoutePaths.rentEstimate),
            ),
            const SizedBox(height: 12),
            for (final item in items) ...[
              _ServiceTile(
                title: item.$1,
                body: item.$2,
                onTap: () {
                  services.selectService(item.$1);
                  context.push(RoutePaths.propertyManagement);
                },
              ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}

class _ServiceTile extends StatelessWidget {
  const _ServiceTile({
    required this.title,
    required this.body,
    required this.onTap,
  });

  final String title;
  final String body;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: AppStrings.home == AppStrings.home ? AppColors.surface : AppColors.surface, // dummy reference to ensure AppColors
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTextStyles.body14.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(body, style: AppTextStyles.caption.copyWith(height: 20 / 12)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, size: 18, color: AppColors.muted),
          ],
        ),
      ),
    );
  }
}
