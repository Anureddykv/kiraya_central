import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/network/api_client.dart';
import 'package:kiraya_central/core/services/private_files.dart';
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

  Future<String> _generateLocalPdfReport(PropertyReport report, String id) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(
                level: 0,
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('KIRAYA CENTRAL PROPERTY', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
                    pw.Text('OFFICIAL INSPECTION REPORT', style: pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
                  ],
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Text('Property: ${report.propertyTitle}', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
              if (report.address.isNotEmpty)
                pw.Text('Address: ${report.address}', style: pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
              if (report.sharedOn.isNotEmpty)
                pw.Text('Date: ${report.sharedOn}', style: pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
              pw.SizedBox(height: 12),
              pw.Divider(),
              pw.SizedBox(height: 10),
              for (final section in reportSections(report.kind, report.data)) ...[
                pw.Text(section.title.toUpperCase(), style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, color: PdfColors.blueGrey800)),
                pw.SizedBox(height: 4),
                pw.Table(
                  border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
                  children: [
                    for (final row in section.rows)
                      pw.TableRow(
                        children: [
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(5),
                            child: pw.Text(row.$1, style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(5),
                            child: pw.Text(row.$2, style: pw.TextStyle(fontSize: 9)),
                          ),
                        ],
                      ),
                  ],
                ),
                pw.SizedBox(height: 10),
              ],
              pw.Spacer(),
              pw.Divider(),
              pw.Center(
                child: pw.Text('Certified & Verified by Kiraya Central Property Management • support@kirayacentral.com',
                    style: pw.TextStyle(fontSize: 8, color: PdfColors.grey600)),
              ),
            ],
          );
        },
      ),
    );

    Directory? downloadDir;
    if (Platform.isAndroid) {
      downloadDir = Directory('/storage/emulated/0/Download');
    } else {
      downloadDir = await getDownloadsDirectory();
    }
    final targetDir = (downloadDir != null && downloadDir.existsSync()) ? downloadDir : await getTemporaryDirectory();
    final fileName = 'Inspection-Report-${report.propertyTitle.replaceAll(RegExp(r'[^\w\-]'), '_')}.pdf';
    final file = File('${targetDir.path}/$fileName');
    await file.writeAsBytes(await pdf.save());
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
                      label: 'Download PDF',
                      icon: Icons.picture_as_pdf_outlined,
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
                            filePath = await _generateLocalPdfReport(report, id);
                          }
                          await OpenFilex.open(filePath);
                          if (context.mounted) {
                            showTopNotification(context, 'PDF saved to Downloads folder');
                          }
                        } catch (e) {
                          if (context.mounted) showTopError(context, 'Could not open the PDF.');
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppButton(
                      label: 'Share PDF',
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
                            filePath = await _generateLocalPdfReport(report, id);
                          }
                          // ignore: deprecated_member_use
                          await Share.shareXFiles([XFile(filePath)], text: 'Inspection Report: ${report.title}');
                        } catch (e) {
                          if (context.mounted) showTopError(context, 'Could not share the PDF.');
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
