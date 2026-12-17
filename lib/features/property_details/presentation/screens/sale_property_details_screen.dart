import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:get/get.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/features/property_details/presentation/controllers/property_details_controller.dart';
import 'package:kiraya_central/features/property_details/presentation/widgets/property_details_body.dart';
import 'package:kiraya_central/shared/widgets/app_error_widget.dart';
import 'package:kiraya_central/shared/widgets/app_loading_indicator.dart';

class SalePropertyDetailsScreen extends StatelessWidget {
  const SalePropertyDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final id = GoRouterState.of(context).pathParameters['id'] ?? 'sale-1';
    final controller = Get.put(
      PropertyDetailsController(type: 'sell', id: id),
      tag: 'sell_$id',
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: AppLoadingIndicator());
          }
          if (controller.hasError.value || controller.listing.value == null) {
            return AppErrorWidget(
              onRetry: () => controller.loadListingDetails('sell', id),
            );
          }
          return PropertyDetailsBody(listing: controller.listing.value!);
        }),
      ),
    );
  }
}
