import 'package:material_ui/material_ui.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/network/api_client.dart';
import 'package:kiraya_central/core/services/private_files.dart';
import 'package:kiraya_central/features/managed/data/models/managed_models.dart';
import 'package:kiraya_central/features/managed/data/repositories/managed_repository_impl.dart';
import 'package:kiraya_central/features/managed/presentation/widgets/private_file_tap.dart';
import 'package:kiraya_central/features/managed/presentation/widgets/property_papers.dart';
import 'package:kiraya_central/features/managed/presentation/widgets/report_rows.dart';
import 'package:kiraya_central/shared/widgets/app_app_bar.dart';
import 'package:kiraya_central/shared/widgets/app_button.dart';
import 'package:kiraya_central/shared/widgets/app_loading_indicator.dart';
import 'package:kiraya_central/shared/widgets/app_network_image.dart';
import 'package:kiraya_central/shared/widgets/loaded_view.dart';
import 'package:url_launcher/url_launcher.dart';

class ManagedPropertyScreen extends StatelessWidget {
  const ManagedPropertyScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) {
    final repository = ManagedRepositoryImpl();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppAppBar(title: 'Managed property'),
      body: LoadedView(
        load: () async => (
          await repository.getProperty(id),
          await repository.getPapers('watch', id),
        ),
        loadingWidget: const _ManagedPropertySkeleton(),
        builder: (context, loaded) {
          final (details, (reports, documents)) = loaded;
          final p = details.property;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
            children: [
              Text(p.title, style: AppTextStyles.h2),
              const SizedBox(height: 4),
              Text(p.address, style: AppTextStyles.muted14),
              const SizedBox(height: 16),
              ReportRows([
                ('Service', p.service),
                if (p.frequency.isNotEmpty) ('Updates', p.frequency),
              ]),
              if (details.photos.isNotEmpty) ...[
                const SizedBox(height: 16),
                SizedBox(
                  height: 140,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: details.photos.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, i) => ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: AppNetworkImage(
                        imageUrl: fileUrl(details.photos[i]),
                        width: 200,
                        height: 140,
                      ),
                    ),
                  ),
                ),
              ],
              if (details.videoLink.isNotEmpty) ...[
                const SizedBox(height: 16),
                AppButton(
                  label: 'Watch the video',
                  icon: Icons.play_circle_outline,
                  variant: AppButtonVariant.outline,
                  onPressed: () => launchUrl(
                    Uri.parse(details.videoLink),
                    mode: LaunchMode.externalApplication,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Text('Photos & videos from our visits', style: AppTextStyles.h3),
              const SizedBox(height: 12),
              if (details.media.isEmpty)
                Text('Nothing here yet.', style: AppTextStyles.muted14)
              else
                GridView.count(
                  crossAxisCount: 3,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 0.8,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [for (final m in details.media) _MediaTile(m)],
                ),
              const SizedBox(height: 24),
              PropertyPapers(reports: reports, documents: documents),
              if (details.builder.isNotEmpty) ...[
                const SizedBox(height: 24),
                Text('Builder', style: AppTextStyles.h3),
                const SizedBox(height: 12),
                ReportRows([for (final e in details.builder.entries) (e.key, e.value)]),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _ManagedPropertySkeleton extends StatelessWidget {
  const _ManagedPropertySkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
      children: [
        ShimmerLoading(
          child: Container(
            height: 28,
            width: 220,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(AppRadius.sm)),
          ),
        ),
        const SizedBox(height: 8),
        ShimmerLoading(
          child: Container(
            height: 16,
            width: 160,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(AppRadius.sm)),
          ),
        ),
        const SizedBox(height: 20),
        ShimmerLoading(
          child: Container(
            height: 140,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(AppRadius.md)),
          ),
        ),
        const SizedBox(height: 24),
        ShimmerLoading(
          child: Container(
            height: 24,
            width: 180,
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(AppRadius.sm)),
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 3,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 0.8,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (int i = 0; i < 6; i++)
              ShimmerLoading(
                child: Container(
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(AppRadius.sm)),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _MediaTile extends StatelessWidget {
  const _MediaTile(this.media);

  final ManagedMedia media;

  @override
  Widget build(BuildContext context) => PrivateFileTap(
        url: media.url,
        name: 'visit-${media.id}',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: SizedBox.expand(
                  child: media.isVideo
                      ? const ColoredBox(
                          color: AppColors.photoFallback,
                          child: Icon(Icons.play_circle_outline, size: 32, color: AppColors.ink),
                        )
                      : AppNetworkImage(
                          imageUrl: fileUrl(media.url),
                          headers: ApiClient.instance.authHeaders,
                        ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              media.addedOn,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption,
            ),
          ],
        ),
      );
}
