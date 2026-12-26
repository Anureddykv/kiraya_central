import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/features/profile/presentation/controllers/profile_controller.dart';
import 'package:kiraya_central/features/authentication/presentation/controllers/auth_controller.dart';
import 'package:kiraya_central/shared/widgets/contact_details_sheet.dart';
import 'package:kiraya_central/features/services/presentation/controllers/services_controller.dart';
import 'package:kiraya_central/features/services/presentation/screens/services_screen.dart';
import 'package:kiraya_central/shared/widgets/app_button.dart';

class PropertyManagementScreen extends StatelessWidget {
  const PropertyManagementScreen({super.key});

  static List<String> _getIncluded(String serviceTitle) {
    switch (serviceTitle) {
      case 'Property management':
        return [
          'End-to-end tenant sourcing & background verification',
          'Rent collection & automated monthly payouts',
          'Regular property inspections & photo reports',
          'Maintenance coordination & repair management',
        ];
      case 'Tenant finding':
        return [
          'Professional property photography & video tour',
          'Premium listing syndication across portals',
          'Rigorous tenant background & employment screening',
          'Standardized rental agreement & lease signing',
        ];
      case 'Tenant verification':
        return [
          'Comprehensive police verification & ID check',
          'Employment & income verification',
          'Previous landlord reference check',
          'Detailed verification report delivered in 48 hours',
        ];
      case 'Rental agreements':
        return [
          'Legally vetted e-stamp rental agreement',
          'Doorstep biometric execution & notarization',
          'Customizable clauses for deposit & notice period',
          'Digital copy access anytime via mobile app',
        ];
      case 'Rent collection':
        return [
          'Automated monthly rent collection reminders',
          'Direct bank-to-bank secure transfers',
          'Digital rent receipts & transaction tracking',
          'Follow-up on delayed payments & grace periods',
        ];
      case 'Maintenance':
        return [
          'Verified professional plumbers, electricians & carpenters',
          'Transparent upfront pricing with zero hidden fees',
          'Quality assurance inspection after service completion',
          '30-day service warranty on repair work',
        ];
      case 'Inspections':
        return [
          'Detailed move-in & move-out condition audits',
          'High-resolution photo and video documentation',
          'Appliance & fixture functional testing',
          'Comprehensive digital inspection report shared instantly',
        ];
      case 'NRI property management':
        return [
          'Dedicated relationship manager for overseas owners',
          'Secure digital document vault & video walkthroughs',
          'Utility bill payments & property tax management',
          'Full transparent financial accounting statements',
        ];
      default:
        return [
          'Initial consultation at no cost',
          'Dedicated contact from our team',
          'Written summary of all checks and actions taken',
          'Regular updates on progress',
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final services = findOrPutController(() => ServicesController());
    final profile = findOrPutController(() => ProfileController());

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        shape: const Border(bottom: BorderSide(color: AppColors.border)),
        leading: Obx(
          () => IconButton(
            onPressed: () => context.pop(),
            icon: Icon(
              profile.isAndroidPlatform
                  ? Icons.arrow_back
                  : Icons.chevron_left,
              color: AppColors.muted,
            ),
          ),
        ),
        title: Obx(
          () => Text(services.selectedServiceTitle.value, style: AppTextStyles.h3),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
              children: [
                Obx(
                  () => Text(
                    services.selectedServiceTitle.value,
                    style: AppTextStyles.h2,
                  ),
                ),
                const SizedBox(height: 12),
                Obx(
                  () => Text(
                    ServicesScreen.items
                        .firstWhere(
                          (s) => s.$1 == services.selectedServiceTitle.value,
                          orElse: () => ('Service', 'Professional service offering.'),
                        )
                        .$2,
                    style: AppTextStyles.muted14.copyWith(height: 22 / 14),
                  ),
                ),
                const SizedBox(height: 24),
                Text("What's included", style: AppTextStyles.h3),
                const SizedBox(height: 12),
                Obx(() {
                  final items = _getIncluded(services.selectedServiceTitle.value);
                  return Column(
                    children: [
                      for (final item in items)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            children: [
                              Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  color: AppColors.ink.withValues(alpha: 0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.check, size: 12, color: AppColors.ink),
                              ),
                              const SizedBox(width: 12),
                              Expanded(child: Text(item, style: AppTextStyles.body14)),
                            ],
                          ),
                        ),
                    ],
                  );
                }),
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
                  final title = services.selectedServiceTitle.value;
                  final requested = services.hasRequestedCallback(title);
                  return AppButton(
                    label:
                        requested ? 'Callback requested' : 'Request a callback',
                    enabled: !requested,
                    onPressed:
                        requested
                            ? null
                            : () {
                                final user = findOrPutController(
                                  () => AuthController(),
                                ).currentUser.value;
                                showDetailsSheet(
                                  context,
                                  title: 'Request a callback',
                                  submitLabel: 'Request callback',
                                  fields: [
                                    DetailsField('Name', value: user?.name ?? ''),
                                    DetailsField(
                                      'Phone',
                                      value: user?.phone ?? '',
                                      isPhone: true,
                                    ),
                                  ],
                                  onSubmit: (v) => services.requestCallback(
                                    title,
                                    name: v[0],
                                    phone: v[1],
                                  ),
                                );
                              },
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
