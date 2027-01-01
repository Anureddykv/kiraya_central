import 'dart:io';
import 'package:kiraya_central/core/services/private_files.dart' show fileUrl;
import 'package:material_ui/material_ui.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/network/api_client.dart';
import 'package:kiraya_central/features/managed/data/models/managed_models.dart';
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

  Future<String> _generateLocalReportFile(PropertyReport report, String id) async {
    final folder = Directory('${(await getTemporaryDirectory()).path}/reports');
    if (!folder.existsSync()) folder.createSync(recursive: true);
    final file = File('${folder.path}/Inspection-Report-${report.propertyTitle.replaceAll(RegExp(r'[^\w\-]'), '_')}.txt');

    final buffer = StringBuffer();
    buffer.writeln('╔════════════════════════════════════════════════════╗');
    buffer.writeln('║               KIRAYA CENTRAL PROPERTY              ║');
    buffer.writeln('║              OFFICIAL INSPECTION REPORT            ║');
    buffer.writeln('╚════════════════════════════════════════════════════╝\n');

    buffer.writeln(' REPORT DETAILS');
    buffer.writeln(' ────────────────────────────────────────────────────');
    buffer.writeln(' • Report Title   : ${report.title}');
    buffer.writeln(' • Property       : ${report.propertyTitle}');
    if (report.address.isNotEmpty) {
      buffer.writeln(' • Address        : ${report.address}');
    }
    if (report.sharedOn.isNotEmpty) {
      buffer.writeln(' • Inspection Date: ${report.sharedOn}');
    }
    buffer.writeln('─────────────────────────────────────────────────────\n');

    for (final section in reportSections(report.kind, report.data)) {
      buffer.writeln(' [ ${section.title.toUpperCase()} ]');
      buffer.writeln(' ───────────────────────────────────────────────────');
      for (final row in section.rows) {
        final label = row.$1.padRight(24);
        buffer.writeln('   $label: ${row.$2}');
      }
      if (section.text.isNotEmpty) {
        buffer.writeln('   Notes: ${section.text}');
      }
      buffer.writeln('');
    }

    buffer.writeln('─────────────────────────────────────────────────────');
    buffer.writeln(' Certified & Verified by Kiraya Central Management');
    buffer.writeln(' Support: support@kirayacentral.com');
    buffer.writeln('=====================================================');

    await file.writeAsString(buffer.toString());
    return file.path;
  }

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
                        try {
                          String filePath;
                          if (report.photos.isNotEmpty) {
                            final fileUrlToOpen = report.photos.first.url;
                            final folder = Directory('${(await getTemporaryDirectory()).path}/opened');
                            if (folder.existsSync()) folder.deleteSync(recursive: true);
                            folder.createSync();
                            filePath = '${folder.path}/report-$id.pdf';
                            await ApiClient.instance.download(fileUrl(fileUrlToOpen), (_) => filePath);
                          } else {
                            filePath = await _generateLocalReportFile(report, id);
                          }
                          await OpenFilex.open(filePath);
                        } catch (e) {
                          if (context.mounted) showTopError(context, 'Could not open the file.');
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
                        try {
                          String filePath;
                          if (report.photos.isNotEmpty) {
                            final fileUrlToOpen = report.photos.first.url;
                            final folder = Directory('${(await getTemporaryDirectory()).path}/shared');
                            if (!folder.existsSync()) folder.createSync(recursive: true);
                            filePath = '${folder.path}/report-$id.pdf';
                            await ApiClient.instance.download(fileUrl(fileUrlToOpen), (_) => filePath);
                          } else {
                            filePath = await _generateLocalReportFile(report, id);
                          }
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
