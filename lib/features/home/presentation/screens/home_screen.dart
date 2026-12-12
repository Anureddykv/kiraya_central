import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';
import 'package:kiraya_central/shared/widgets/listing_cards.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool rent = true;
  String category = 'All';

  @override
  Widget build(BuildContext context) {
    final listings = demoListings.where((l) => !l.isSale).toList();
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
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
                                'Hyderabad',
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
                  Stack(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.border),
                        ),
                        child: const Icon(Icons.notifications_none, size: 20),
                      ),
                      const Positioned(
                        top: 6,
                        right: 8,
                        child: CircleAvatar(
                          radius: 4,
                          backgroundColor: AppColors.badge,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: GestureDetector(
                onTap: () => context.go(RoutePaths.search),
                child: Container(
                  height: 52,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.search, size: 18, color: AppColors.muted),
                      const SizedBox(width: 12),
                      Text(
                        'Search locality, landmark…',
                        style: AppTextStyles.muted14,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                height: 48,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.photoFallback,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Row(
                  children: [
                    _seg('Rent', rent, () => setState(() => rent = true)),
                    _seg('Buy', !rent, () => setState(() => rent = false)),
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
                  for (final chip in [
                    'All',
                    'Apartment',
                    'Villa',
                    'Penthouse',
                    'Plot',
                  ])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(chip),
                        selected: category == chip,
                        onSelected: (_) => setState(() => category = chip),
                        selectedColor: AppColors.ink,
                        backgroundColor: AppColors.surface,
                        labelStyle: AppTextStyles.medium14.copyWith(
                          color: category == chip
                              ? AppColors.surface
                              : AppColors.muted,
                        ),
                        side: BorderSide(
                          color: category == chip
                              ? AppColors.ink
                              : AppColors.border,
                        ),
                        shape: const StadiumBorder(),
                        showCheckmark: false,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SectionHeader(
              title: 'New listings',
              onSeeAll: () => context.push(RoutePaths.searchResults),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 248,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: listings.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, i) {
                  final item = listings[i];
                  return HorizontalListingCard(
                    listing: item,
                    onTap: () => context.push('/property/rent/${item.id}'),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            SectionHeader(
              title: 'Near you',
              onSeeAll: () => context.push(RoutePaths.searchResults),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  for (final item in listings.take(3)) ...[
                    CompactListingRow(
                      listing: item,
                      onTap: () => context.push('/property/rent/${item.id}'),
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Text('Our services', style: AppTextStyles.title),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _service(Icons.apartment, 'Property management'),
                    const SizedBox(width: 8),
                    _service(Icons.verified_user_outlined, 'Tenant verification'),
                    const SizedBox(width: 8),
                    _service(Icons.description_outlined, 'Rental agreements'),
                    const SizedBox(width: 8),
                    _service(Icons.public, 'NRI services'),
                  ],
                ),
              ),
            ),
          ],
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

  Widget _service(IconData icon, String label) {
    return Expanded(
      child: GestureDetector(
        onTap: () => context.push(RoutePaths.services),
        child: Container(
          constraints: const BoxConstraints(minHeight: 82),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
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
}
