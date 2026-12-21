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

  static const included = [
    'Initial consultation at no cost',
    'Dedicated contact from our team',
    'Written summary of all checks and actions taken',
    'Regular updates on progress',
  ];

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
                        .firstWhere((s) => s.$1 == services.selectedServiceTitle.value)
                        .$2,
                    style: AppTextStyles.muted14.copyWith(height: 22 / 14),
                  ),
                ),
                const SizedBox(height: 24),
                Text("What's included", style: AppTextStyles.h3),
                const SizedBox(height: 12),
                for (final item in included)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        Container(
                          width: 20,
                          height: 20,
                          decoration: const BoxDecoration(
                            color: AppColors.photoFallback,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.check, size: 12),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Text(item, style: AppTextStyles.body14)),
                      ],
                    ),
                  ),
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
