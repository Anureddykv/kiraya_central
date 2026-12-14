import 'package:material_ui/material_ui.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';

class AppLoadingIndicator extends StatelessWidget {
  const AppLoadingIndicator({super.key, this.itemCount = 2});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _block(width: 120, height: 32, radius: AppRadius.sm),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _block(height: 36, radius: AppRadius.sm)),
            const SizedBox(width: 8),
            Expanded(child: _block(height: 36, radius: AppRadius.sm)),
          ],
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < itemCount; i++) ...[
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _block(width: double.infinity, height: 180, radius: 0),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _block(width: 220, height: 16, radius: 4),
                      const SizedBox(height: 8),
                      _block(width: 140, height: 14, radius: 4),
                      const SizedBox(height: 10),
                      _block(width: 110, height: 18, radius: 4),
                      const SizedBox(height: 8),
                      _block(width: 180, height: 12, radius: 4),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }

  static Widget _block({
    double? width,
    required double height,
    required double radius,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.photoFallback,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
