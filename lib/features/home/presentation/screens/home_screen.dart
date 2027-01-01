import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/constants/app_strings.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/features/home/presentation/controllers/home_controller.dart';
import 'package:kiraya_central/features/profile/presentation/controllers/profile_controller.dart';
import 'package:kiraya_central/features/search/presentation/controllers/property_search_controller.dart';
import 'package:kiraya_central/features/services/presentation/controllers/services_controller.dart';
import 'package:kiraya_central/shared/widgets/app_error_widget.dart';
import 'package:kiraya_central/shared/widgets/app_loading_indicator.dart';
import 'package:kiraya_central/shared/widgets/listing_cards.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = findOrPutController(() => HomeController());
    final profile = findOrPutController(() => ProfileController());
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Obx(() {
          final isAndroid = profile.isAndroidPlatform;
          final listings = controller.newListings;
          final nearYou = controller.nearYouListings;
          final rent = controller.isRent.value;
          final category = controller.selectedCategory.value;

          return ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              if (isAndroid)
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    border: Border(bottom: BorderSide(color: AppColors.border)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => _showCityPicker(context, controller),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 16,
                              color: AppColors.ink,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              controller.selectedCity.value,
                              style: AppTextStyles.title.copyWith(fontSize: 16),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.keyboard_arrow_down,
                              size: 18,
                              color: AppColors.ink,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on_outlined,
                                  size: 15,
                                  color: AppColors.muted,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    controller.selectedCity.value,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.muted14,
                                  ),
                                ),
                                const Icon(
                                  Icons.chevron_right,
                                  size: 14,
                                  color: AppColors.muted,
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Find your home',
                              style: AppTextStyles.h1.copyWith(height: 28.8 / 24),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: GestureDetector(
                  onTap: () => context.go(RoutePaths.search),
                  child: Container(
                    height: 52,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: isAndroid
                          ? AppColors.photoFallback
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(
                        isAndroid ? AppRadius.full : AppRadius.md,
                      ),
                      border: isAndroid
                          ? null
                          : Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.search,
                            size: 18, color: AppColors.muted),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            AppStrings.searchHint,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.muted14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: isAndroid
                    ? Container(
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(color: AppColors.focusBorder),
                        ),
                        child: Row(
                          children: [
                            _androidSeg(
                              AppStrings.rent,
                              rent,
                              () => controller.setRentMode(true),
                              isLeft: true,
                            ),
                            Container(width: 1, color: AppColors.focusBorder),
                            _androidSeg(
                              AppStrings.buy,
                              !rent,
                              () => controller.setRentMode(false),
                              isLeft: false,
                            ),
                          ],
                        ),
                      )
                    : Container(
                        height: 48,
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppColors.photoFallback,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Row(
                          children: [
                            _seg(AppStrings.rent, rent,
                                () => controller.setRentMode(true)),
                            _seg(AppStrings.buy, !rent,
                                () => controller.setRentMode(false)),
                          ],
                        ),
                      ),
              ),
              const SizedBox(height: 16),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    for (final chip in HomeController.categoryCodes.keys)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(chip),
                          selected: category == chip,
                          onSelected: (_) => controller.selectCategory(chip),
                          selectedColor: isAndroid
                              ? AppColors.photoFallback
                              : AppColors.ink,
                          backgroundColor: AppColors.surface,
                          checkmarkColor: AppColors.ink,
                          labelStyle: AppTextStyles.medium14.copyWith(
                            color: category == chip
                                ? (isAndroid
                                    ? AppColors.ink
                                    : AppColors.surface)
                                : AppColors.muted,
                          ),
                          side: BorderSide(
                            color: category == chip
                                ? AppColors.ink
                                : AppColors.border,
                          ),
                          shape: isAndroid
                              ? RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.sm),
                                )
                              : const StadiumBorder(),
                          showCheckmark: isAndroid,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GestureDetector(
                  onTap: () => context.push(RoutePaths.services),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0D151C), Color(0xFF1E293B)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      boxShadow: const [
                        BoxShadow(color: Color(0x22000000), blurRadius: 8, offset: Offset(0, 4)),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.room_service_outlined, color: Colors.white, size: 22),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Professional Property Services',
                                style: AppTextStyles.medium14.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Property management, agreements & more',
                                style: AppTextStyles.caption.copyWith(
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.white),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SectionHeader(
                title: 'New listings',
                onSeeAll: () => _seeAll(context, controller),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 265,
                child: controller.hasError.value
                    ? Center(child: OfflineBanner(onRetry: controller.loadHomeData))
                    : controller.isLoading.value && listings.isEmpty
                    ? ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        scrollDirection: Axis.horizontal,
                        itemCount: 3,
                        separatorBuilder: (_, _) => const SizedBox(width: 12),
                        itemBuilder: (_, _) => const HorizontalListingCardSkeleton(),
                      )
                    : listings.isEmpty
                        ? Center(
                            child: Text(
                              category == 'All'
                                  ? 'No listings yet'
                                  : 'No ${category.toLowerCase()} listings right now',
                              style: AppTextStyles.muted14,
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            scrollDirection: Axis.horizontal,
                            itemCount: listings.length,
                            separatorBuilder: (_, _) => const SizedBox(width: 12),
                            itemBuilder: (context, i) {
                              final item = listings[i];
                              return HorizontalListingCard(
                                listing: item,
                                onTap: () => context.push(
                                  item.isSale
                                      ? '/property/sale/${item.id}'
                                      : '/property/rent/${item.id}',
                                ),
                              );
                            },
                          ),
              ),
              const SizedBox(height: 20),
              SectionHeader(
                title: 'Near you',
                onSeeAll: () => _seeAll(
                  context,
                  controller,
                  near: controller.selectedCity.value,
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: controller.isLoading.value && nearYou.isEmpty
                    ? Column(
                        children: const [
                          CompactListingRowSkeleton(),
                          SizedBox(height: 12),
                          CompactListingRowSkeleton(),
                        ],
                      )
                    : Column(
                        children: [
                          if (nearYou.isEmpty && !controller.hasError.value)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Text(
                                'Nothing near ${controller.selectedCity.value} yet',
                                style: AppTextStyles.muted14,
                              ),
                            ),
                          for (final item in nearYou) ...[
                            CompactListingRow(
                              listing: item,
                              onTap: () => context.push(
                                item.isSale
                                    ? '/property/sale/${item.id}'
                                    : '/property/rent/${item.id}',
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                        ],
                      ),
              ),
              SectionHeader(
                title: 'Our services',
                onSeeAll: () => context.push(RoutePaths.services),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _service(context, Icons.apartment, AppStrings.propertyManagement),
                      const SizedBox(width: 8),
                      _service(
                        context,
                        Icons.verified_user_outlined,
                        AppStrings.tenantVerification,
                      ),
                      const SizedBox(width: 8),
                      _service(
                        context,
                        Icons.description_outlined,
                        AppStrings.rentalAgreementsTitle,
                      ),
                      const SizedBox(width: 8),
                      _service(context, Icons.public, AppStrings.nriServices),
                    ],
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  void _seeAll(BuildContext context, HomeController home, {String? near}) {
    findOrPutController(() => PropertySearchController())
        .browse(home.isRent.value ? AppStrings.rent : AppStrings.buy, near: near);
    context.push(RoutePaths.searchResults);
  }

  Widget _androidSeg(
    String label,
    bool selected,
    VoidCallback onTap, {
    required bool isLeft,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.photoFallback : AppColors.surface,
            borderRadius: BorderRadius.horizontal(
              left: isLeft ? const Radius.circular(AppRadius.md) : Radius.zero,
              right: !isLeft
                  ? const Radius.circular(AppRadius.md)
                  : Radius.zero,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (selected) ...[
                const Icon(Icons.check, size: 16, color: AppColors.ink),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: AppTextStyles.medium14.copyWith(
                  color: selected ? AppColors.ink : AppColors.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _seg(String label, bool selected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            boxShadow: selected
                ? const [
                    BoxShadow(
                      color: Color(0x14101828),
                      blurRadius: 1,
                      offset: Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: AppTextStyles.medium14.copyWith(
              color: selected ? AppColors.ink : AppColors.muted,
            ),
          ),
        ),
      ),
    );
  }

  Widget _service(BuildContext context, IconData icon, String label) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          final services = findOrPutController(() => ServicesController());
          services.selectService(label);
          if (label == AppStrings.rentEstimate) {
            context.push(RoutePaths.rentEstimate);
          } else {
            context.push(RoutePaths.propertyManagement);
          }
        },
        child: Container(
          constraints: const BoxConstraints(minHeight: 92),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 22, color: AppColors.ink),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.serviceLabel,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showCityPicker(BuildContext context, HomeController home) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Select City', style: AppTextStyles.h2),
                const SizedBox(height: 16),
                for (final city in ['Hyderabad', 'Bengaluru', 'Mumbai', 'Pune'])
                  ListTile(
                    title: Text(city, style: AppTextStyles.body14),
                    trailing: home.selectedCity.value == city
                        ? const Icon(Icons.check, color: AppColors.ink)
                        : null,
                    onTap: () {
                      home.selectCity(city);
                      Navigator.of(sheetContext).pop();
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
