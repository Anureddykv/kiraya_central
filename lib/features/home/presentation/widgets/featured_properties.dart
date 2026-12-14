import 'package:material_ui/material_ui.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/constants/app_strings.dart';

class FeaturedPropertiesSection extends StatelessWidget {
  const FeaturedPropertiesSection({
    super.key,
    required this.title,
    required this.onSeeAll,
    required this.children,
  });

  final String title;
  final VoidCallback onSeeAll;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Text(title, style: AppTextStyles.h2),
              const Spacer(),
              GestureDetector(
                onTap: onSeeAll,
                child: Text(AppStrings.seeAll, style: AppTextStyles.medium14),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                children[i],
                if (i < children.length - 1) const SizedBox(width: 12),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
