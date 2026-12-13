import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/features/services/presentation/controllers/services_controller.dart';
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
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.chevron_left),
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
                Text(
                  'Hand over the whole tenancy — finding the tenant, collecting rent and looking after the property.',
                  style: AppTextStyles.muted14.copyWith(height: 22 / 14),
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
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            child: Obx(() {
              final title = services.selectedServiceTitle.value;
              final requested = services.hasRequestedCallback(title);
              return AppButton(
                label: requested ? 'Callback requested' : 'Request a callback',
                enabled: !requested,
                onPressed: requested
                    ? null
                    : () => services.requestCallback(title),
              );
            }),
          ),
        ],
      ),
    );
  }
}
