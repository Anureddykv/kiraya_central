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

class PropertyPriceAndSizeScreen extends StatelessWidget {
  const PropertyPriceAndSizeScreen({super.key});

  static const _bathroomOptions = ['1', '2', '3', '4+'];

  @override
  Widget build(BuildContext context) {
    final controller = findOrPutController(() => PropertyListingController());
    return ListingWizardScaffold(
      step: 3,
      stepLabel: 'Price & size',
      title: 'Price & size',
      onContinue: () {
        controller.setStep(4);
        context.push(RoutePaths.listingDetails);
      },
      child: Obx(() {
        final draft = controller.draft.value;
        return Column(
          children: [
            AppTextField(
              label: draft.listingType == 'For rent'
                  ? 'Monthly rent (₹)'
                  : 'Expected price (₹)',
              hint: '30000',
              initialValue: draft.monthlyRent,
              keyboardType: TextInputType.number,
              onChanged: controller.setMonthlyRent,
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AppTextField(
                    label: 'Area (sq ft)',
                    hint: '1500',
                    initialValue: draft.areaSqFt,
                    keyboardType: TextInputType.number,
                    onChanged: controller.setAreaSqFt,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Bathrooms', style: AppTextStyles.medium14),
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
                            value: _bathroomOptions.contains(draft.bathrooms)
                                ? draft.bathrooms
                                : null,
                            hint: Text('Select', style: AppTextStyles.body14),
                            isExpanded: true,
                            icon: const Icon(Icons.keyboard_arrow_down,
                                color: AppColors.ink),
                            style: AppTextStyles.body14,
                            items: [
                              for (final b in _bathroomOptions)
                                DropdownMenuItem(value: b, child: Text(b)),
                            ],
                            onChanged: (v) {
                              if (v != null) controller.setBathrooms(v);
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        );
      }),
    );
  }
}
