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

class PropertyPhotosScreen extends StatelessWidget {
  const PropertyPhotosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = findOrPutController(() => PropertyListingController());
    return ListingWizardScaffold(
      step: 5,
      stepLabel: 'Photos',
      title: 'Photos',
      onContinue: () {
        if (controller.finishStep(5)) context.push(RoutePaths.listingReview);
      },
      child: Obx(() {
        final photos = controller.draft.value.photos;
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
                        photos.isEmpty
                            ? 'At least 1 required'
                            : '${photos.length} photo(s) selected',
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (photos.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < photos.length; i++)
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          child: Image.file(
                            File(photos[i]),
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
                        ),
                        Positioned(
                          top: 4,
                          right: 4,
                          child: GestureDetector(
                            onTap: () => controller.removePhotoAt(i),
                            child: const CircleAvatar(
                              radius: 10,
                              backgroundColor: AppColors.ink,
                              child: Icon(
                                Icons.close,
                                size: 12,
                                color: AppColors.surface,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ],
        );
      }),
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
