import 'package:material_ui/material_ui.dart';
import 'package:kiraya_central/shared/widgets/app_button.dart';

class SocialLoginButton extends StatelessWidget {
  const SocialLoginButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon = Icons.g_mobiledata,
  });

  final String label;
  final VoidCallback onPressed;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return AppButton(
      label: label,
      variant: AppButtonVariant.outline,
      icon: icon,
      iconSize: 22,
      height: 54,
      onPressed: onPressed,
    );
  }
}
