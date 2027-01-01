import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/network/api_client.dart';
import 'package:kiraya_central/core/services/private_files.dart';
import 'package:kiraya_central/features/managed/data/models/report_sections.dart';
import 'package:kiraya_central/features/managed/data/repositories/managed_repository_impl.dart';
import 'package:kiraya_central/features/managed/presentation/widgets/private_file_tap.dart';
import 'package:kiraya_central/features/managed/presentation/widgets/report_rows.dart';
import 'package:kiraya_central/shared/widgets/app_app_bar.dart';
import 'package:kiraya_central/shared/widgets/app_button.dart';
import 'package:kiraya_central/shared/widgets/app_network_image.dart';
import 'package:kiraya_central/shared/widgets/app_top_notification.dart';
import 'package:kiraya_central/shared/widgets/loaded_view.dart';

class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.background,
        appBar: const AppAppBar(title: 'Report'),
        body: LoadedView(
          load: () => ManagedRepositoryImpl().getReport(id),
          builder: (context, report) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
            children: [
              Text(report.title, style: AppTextStyles.h2),
              const SizedBox(height: 4),
              Text(report.propertyTitle, style: AppTextStyles.medium14),
              if (report.address.isNotEmpty) Text(report.address, style: AppTextStyles.muted14),
              if (report.sharedOn.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text('Shared on ${report.sharedOn}', style: AppTextStyles.caption),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: 'Download',
                      icon: Icons.download_outlined,
                      variant: AppButtonVariant.outline,
                      onPressed: () async {
                        final fileUrlToOpen = report.photos.isNotEmpty ? report.photos.first.url : '';
                        final problem = await openPrivateFile(fileUrlToOpen, name: 'report-$id');
                        if (problem != null && context.mounted) {
                          showTopError(context, problem);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppButton(
                      label: 'Share',
                      icon: Icons.share_outlined,
                      variant: AppButtonVariant.outline,
                      onPressed: () async {
                        final fileUrlToOpen = report.photos.isNotEmpty ? report.photos.first.url : '';
                        if (fileUrlToOpen.isEmpty) {
                          showTopError(context, 'No file available to share.');
                          return;
                        }
                        try {
                          final folder = Directory('${(await getTemporaryDirectory()).path}/shared');
                          if (!folder.existsSync()) folder.createSync(recursive: true);
                          final filePath = '${folder.path}/report-$id.pdf';
                          await ApiClient.instance.download(fileUrl(fileUrlToOpen), (_) => filePath);
                          // ignore: deprecated_member_use
                          await Share.shareXFiles([XFile(filePath)], text: 'Inspection Report: ${report.title}');
                        } catch (e) {
                          if (context.mounted) showTopError(context, 'Could not share the report.');
                        }
                      },
                    ),
                  ),
                ],
              ),
              for (final section in reportSections(report.kind, report.data)) ...[
                const SizedBox(height: 24),
                Text(section.title, style: AppTextStyles.h3),
                const SizedBox(height: 12),
                if (section.rows.isNotEmpty) ReportRows(section.rows),
                if (section.text.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: section.rows.isEmpty ? 0 : 8),
                    child: Text(section.text, style: AppTextStyles.body14),
                  ),
              ],
              if (report.photos.isNotEmpty) ...[
                const SizedBox(height: 24),
                Text('Photos', style: AppTextStyles.h3),
              ],
              for (final (i, photo) in report.photos.indexed) ...[
                const SizedBox(height: 12),
                PrivateFileTap(
                  url: photo.url,
                  name: 'report-$id-${i + 1}',
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: AppNetworkImage(
                      imageUrl: fileUrl(photo.url),
                      headers: ApiClient.instance.authHeaders,
                      width: double.infinity,
                      height: 220,
                    ),
                  ),
                ),
                if (photo.caption.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(photo.caption, style: AppTextStyles.caption),
                  ),
              ],
            ],
          ),
        ),
      );
}
