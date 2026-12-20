import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/constants/app_strings.dart';
import 'package:kiraya_central/core/services/private_files.dart';
import 'package:kiraya_central/features/managed/data/repositories/managed_repository_impl.dart';
import 'package:kiraya_central/shared/widgets/app_app_bar.dart';
import 'package:kiraya_central/shared/widgets/app_empty_state.dart';
import 'package:kiraya_central/shared/widgets/app_network_image.dart';
import 'package:kiraya_central/shared/widgets/loaded_view.dart';

class ManagedPropertiesScreen extends StatelessWidget {
  const ManagedPropertiesScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.background,
        appBar: const AppAppBar(title: AppStrings.managedProperties),
        body: LoadedView(
          load: ManagedRepositoryImpl().getProperties,
          builder: (context, properties) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
            children: [
              if (properties.isEmpty)
                AppEmptyState(
                  icon: Icons.apartment,
                  title: 'No managed properties',
                  subtitle:
                      'When we look after a property for you, its photos, reports and documents appear here.',
                  actionLabel: 'See our services',
                  onAction: () => context.push(RoutePaths.services),
                ),
              for (final p in properties)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Material(
                    color: AppColors.surface,
                    shape: RoundedRectangleBorder(
                      side: const BorderSide(color: AppColors.border),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => context.push('${RoutePaths.managedProperties}/${p.id}'),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                              child: AppNetworkImage(
                                imageUrl: fileUrl(p.thumbnail),
                                width: 72,
                                height: 72,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.medium14,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(p.service, style: AppTextStyles.caption),
                                  Text(p.updates, style: AppTextStyles.caption),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right, size: 18, color: AppColors.muted),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
}
