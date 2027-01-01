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
                                  size: 16,
                                  color: AppColors.ink,
                                ),
                                const SizedBox(width: 4),
                                GestureDetector(
                                  onTap: () => _showCityPicker(context, controller),
                                  child: Row(
                                    children: [
                                      Text(
                                        controller.selectedCity.value,
                                        style: AppTextStyles.title.copyWith(fontSize: 16),
                                      ),
                                      const Icon(Icons.keyboard_arrow_down, size: 18, color: AppColors.ink),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GestureDetector(
                  onTap: () => context.push(RoutePaths.search),
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(
                        isAndroid ? AppRadius.full : AppRadius.md,
                      ),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.search, size: 18, color: AppColors.muted),
                        const SizedBox(width: 8),
                        Text(
                          AppStrings.searchHint,
                          style: AppTextStyles.muted14,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: isAndroid
                    ? Container(
                        height: 40,
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          children: [
                            _androidSeg(AppStrings.rent, rent,
                                () => controller.setRentMode(true),
                                isLeft: true),
                            _androidSeg(AppStrings.buy, !rent,
                                () => controller.setRentMode(false),
                                isLeft: false),
                          ],
                        ),
                      )
                    : Container(
                        height: 40,
                        padding: const EdgeInsets.all(3),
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
              // High-Attention Services Banner & Carousel
              SectionHeader(
                title: 'Professional Services',
                onSeeAll: () => context.push(RoutePaths.services),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 96,
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  children: [
                    _serviceCard(context, Icons.apartment, 'Property Management', 'End-to-end tenant & rent care', RoutePaths.propertyManagement),
                    const SizedBox(width: 12),
                    _serviceCard(context, Icons.verified_user_outlined, 'Tenant Verification', 'Police & background checks', RoutePaths.services),
                    const SizedBox(width: 12),
                    _serviceCard(context, Icons.description_outlined, 'Rental Agreements', 'Legally vetted e-stamp agreements', RoutePaths.services),
                    const SizedBox(width: 12),
                    _serviceCard(context, Icons.analytics_outlined, 'Rent Estimate', 'AI monthly rent predictor', RoutePaths.rentEstimate),
                  ],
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

  Widget _serviceCard(BuildContext context, IconData icon, String title, String subtitle, String route) {
    return GestureDetector(
      onTap: () {
        final services = findOrPutController(() => ServicesController());
        services.selectService(title);
        context.push(route);
      },
      child: Container(
        width: 210,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: AppColors.border),
          boxShadow: const [
            BoxShadow(color: Color(0x11000000), blurRadius: 6, offset: Offset(0, 2)),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(icon, size: 22, color: AppColors.ink),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.medium14.copyWith(fontWeight: FontWeight.w700, fontSize: 13),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(color: AppColors.muted, fontSize: 10.5),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _androidSeg(
    String label,
    bool selected,
    VoidCallback onTap, {
    required bool isLeft,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          onTap();
        },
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
