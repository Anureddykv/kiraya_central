import 'package:material_ui/material_ui.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/features/profile/presentation/widgets/account_settings_section.dart';

/// Labels and their values in a bordered box.
class ReportRows extends StatelessWidget {
  const ReportRows(this.rows, {super.key});

  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) => AccountSettingsSection(
        title: '',
        children: [
          for (final (label, value) in rows)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Text(label, style: AppTextStyles.muted14)),
                  const SizedBox(width: 16),
                  Expanded(
                    child: SelectableText(
                      value,
                      textAlign: TextAlign.end,
                      style: AppTextStyles.medium14,
                    ),
                  ),
                ],
              ),
            ),
        ],
      );
}
