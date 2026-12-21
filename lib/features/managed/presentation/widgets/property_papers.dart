import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/features/managed/data/models/managed_models.dart';
import 'package:kiraya_central/features/managed/presentation/widgets/private_file_tap.dart';
import 'package:kiraya_central/features/profile/presentation/widgets/account_settings_section.dart';

/// The reports and documents shared with a property's owner.
class PropertyPapers extends StatelessWidget {
  const PropertyPapers({super.key, required this.reports, required this.documents});

  final List<ReportSummary> reports;
  final List<PropertyDocument> documents;

  @override
  Widget build(BuildContext context) => Column(
        children: [
          AccountSettingsSection(
            title: 'Reports',
            children: [
              if (reports.isEmpty) _empty('No reports yet.'),
              for (final r in reports)
                InkWell(
                  onTap: () => context.push('/reports/${r.id}'),
                  child: _Row(
                    title: r.title,
                    note: r.sharedOn.isEmpty ? '' : 'Shared on ${r.sharedOn}',
                    icon: Icons.chevron_right,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 24),
          AccountSettingsSection(
            title: 'Documents',
            children: [
              if (documents.isEmpty) _empty('No documents yet.'),
              for (final d in documents)
                PrivateFileTap(
                  url: d.url,
                  name: d.name,
                  child: _Row(title: d.name, note: d.addedOn, icon: Icons.file_open_outlined),
                ),
            ],
          ),
        ],
      );

  static Widget _empty(String text) => Padding(
        padding: const EdgeInsets.all(16),
        child: Text(text, style: AppTextStyles.muted14),
      );
}

class _Row extends StatelessWidget {
  const _Row({required this.title, required this.note, required this.icon});

  final String title;
  final String note;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body14,
                  ),
                  if (note.isNotEmpty) Text(note, style: AppTextStyles.caption),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(icon, size: 18, color: AppColors.muted),
          ],
        ),
      );
}
