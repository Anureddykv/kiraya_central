import 'dart:io';
import 'dart:ui' show PathMetric;
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/features/property_listing/presentation/controllers/property_listing_controller.dart';
import 'package:kiraya_central/features/property_listing/presentation/widgets/listing_wizard_scaffold.dart';
import 'package:kiraya_central/shared/widgets/app_button.dart';
import 'package:kiraya_central/shared/widgets/app_network_image.dart';

class PropertyPhotosScreen extends StatelessWidget {
  const PropertyPhotosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = findOrPutController(() => PropertyListingController());
    return ListingWizardScaffold(
      step: 5,
      stepLabel: 'Photos & videos',
      title: 'Photos & videos',
      onContinue: () {
        if (controller.finishStep(5)) context.push(RoutePaths.listingReview);
      },
      child: Obx(() {
        final draft = controller.draft.value;
        final photos = draft.photos;
        final count = photos.length + draft.savedPhotos.length;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: controller.addPhotos,
              child: CustomPaint(
                painter: _DashedBorderPainter(
                  color: AppColors.border,
                  radius: AppRadius.md,
                ),
                child: SizedBox(
                  height: 172,
                  width: double.infinity,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.upload, size: 28, color: AppColors.muted),
                      const SizedBox(height: 12),
                      Text('Tap to add photos', style: AppTextStyles.body14),
                      const SizedBox(height: 8),
                      Text(
                        count == 0 ? 'At least 1 required' : '$count photo(s)',
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (count > 0) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final MapEntry(key: id, value: url) in draft.savedPhotos.entries)
                    _Thumbnail(
                      image: AppNetworkImage(imageUrl: url, width: 72, height: 72),
                      onRemove: () => controller.removeSavedPhoto(id),
                    ),
                  for (final (i, path) in photos.indexed)
                    _Thumbnail(
                      image: Image.file(
                        File(path),
                        width: 72,
                        height: 72,
                        // Decoded small: a grid of full-size photos can run a phone out of memory.
                        cacheWidth: 216,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const SizedBox(
                          width: 72,
                          height: 72,
                          child: Icon(Icons.broken_image_outlined, color: AppColors.muted),
                        ),
                      ),
                      onRemove: () => controller.removePhotoAt(i),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 24),
            Text('Videos (optional)', style: AppTextStyles.medium14),
            const SizedBox(height: 4),
            Text('MP4, MOV or WebM, up to 50 MB each', style: AppTextStyles.caption),
            for (final (i, id) in draft.savedVideos.indexed)
              _VideoRow(
                label: 'Video ${i + 1}',
                onRemove: () => controller.removeSavedVideo(id),
              ),
            for (final (i, path) in draft.videos.indexed)
              _VideoRow(
                label: path.split('/').last,
                onRemove: () => controller.removeVideoAt(i),
              ),
            const SizedBox(height: 12),
            AppButton(
              label: 'Add a video',
              icon: Icons.videocam_outlined,
              variant: AppButtonVariant.outline,
              onPressed: controller.addVideo,
            ),
          ],
        );
      }),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  const _Thumbnail({required this.image, required this.onRemove});

  final Widget image;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ClipRRect(borderRadius: BorderRadius.circular(AppRadius.sm), child: image),
        Positioned(
          top: 0,
          right: 0,
          child: Semantics(
            button: true,
            label: 'Remove photo',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onRemove,
              child: const Padding(
                padding: EdgeInsets.fromLTRB(12, 4, 4, 12),
                child: CircleAvatar(
                  radius: 10,
                  backgroundColor: AppColors.ink,
                  child: Icon(Icons.close, size: 12, color: AppColors.surface),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _VideoRow extends StatelessWidget {
  const _VideoRow({required this.label, required this.onRemove});

  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.videocam_outlined, size: 18, color: AppColors.muted),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.body14,
          ),
        ),
        IconButton(
          tooltip: 'Remove video',
          onPressed: onRemove,
          icon: const Icon(Icons.close, size: 18, color: AppColors.muted),
        ),
      ],
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);

    const dashLength = 6.0;
    const gapLength = 4.0;
    for (final PathMetric metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + dashLength).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashLength + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}
