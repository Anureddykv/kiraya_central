import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/features/property_listing/presentation/controllers/property_listing_controller.dart';
import 'package:kiraya_central/features/property_listing/presentation/widgets/listing_wizard_scaffold.dart';
import 'package:kiraya_central/shared/widgets/app_text_field.dart';

class PropertyLocationScreen extends StatelessWidget {
  const PropertyLocationScreen({super.key});

  static const _cities = ['Hyderabad', 'Bengaluru', 'Mumbai', 'Pune'];

  @override
  Widget build(BuildContext context) {
    final controller = findOrPutController(() => PropertyListingController());
    return ListingWizardScaffold(
      step: 2,
      stepLabel: 'Location',
      title: 'Location',
      onContinue: () {
        if (!controller.validateLocationStep()) return;
        controller.setStep(3);
        context.push(RoutePaths.listingPrice);
      },
      child: Obx(() {
        final draft = controller.draft.value;
        final err = controller.validationError.value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('City', style: AppTextStyles.medium14),
            const SizedBox(height: 8),
            Container(
              height: 52,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.focusBorder),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _cities.contains(draft.city)
                      ? draft.city
                      : _cities.first,
                  isExpanded: true,
                  icon: const Icon(Icons.keyboard_arrow_down,
                      color: AppColors.ink),
                  style: AppTextStyles.body14,
                  items: [
                    for (final c in _cities)
                      DropdownMenuItem(value: c, child: Text(c)),
                  ],
                  onChanged: (v) {
                    if (v != null) controller.setCity(v);
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),
            AppTextField(
              label: 'Locality',
              hint: 'e.g. Kondapur, Gachibowli',
              initialValue: draft.locality,
              onChanged: controller.setLocality,
            ),
            if (err != null) ...[
              const SizedBox(height: 8),
              Text(
                err,
                style: AppTextStyles.caption.copyWith(color: AppColors.error),
              ),
            ],
            const SizedBox(height: 20),
            Container(
              height: 144,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.photoFallback,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.border),
              ),
              child: Text('Drop a pin on the map', style: AppTextStyles.muted14),
            ),
          ],
        );
      }),
    );
  }
}
