import 'package:material_ui/material_ui.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/shared/widgets/app_network_image.dart';

class PropertyImageGallery extends StatelessWidget {
  const PropertyImageGallery({
    super.key,
    required this.images,
    required this.currentIndex,
    required this.onPageChanged,
    required this.pageController,
    required this.isSale,
  });

  final List<String> images;
  final int currentIndex;
  final ValueChanged<int> onPageChanged;
  final PageController pageController;
  final bool isSale;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 288,
      child: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: pageController,
            itemCount: images.length,
            onPageChanged: onPageChanged,
            itemBuilder: (_, index) => AppNetworkImage(
              imageUrl: images[index],
              fit: BoxFit.cover,
            ),
          ),
          const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x99000000), Colors.transparent],
                ),
              ),
            ),
          ),
          if (!isSale)
            Positioned(
              left: 0,
              right: 0,
              bottom: 14,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(images.length, (i) {
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2.5),
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i == currentIndex
                          ? AppColors.surface
                          : const Color(0x80FFFFFF),
                    ),
                  );
                }),
              ),
            ),
          Positioned(
            right: 16,
            bottom: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xA6000000),
                borderRadius: BorderRadius.circular(AppRadius.full),
              ),
              child: Text(
                images.length <= 1
                    ? '1/1'
                    : '${currentIndex + 1}/${images.length}',
                style: AppTextStyles.caption.copyWith(color: AppColors.surface),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
