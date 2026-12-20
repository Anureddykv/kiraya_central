import 'package:material_ui/material_ui.dart';
import 'package:kiraya_central/app/config/app_config.dart';
import 'package:kiraya_central/core/errors/error_handler.dart';
import 'package:kiraya_central/core/network/api_client.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/features/authentication/presentation/controllers/auth_controller.dart';
import 'package:kiraya_central/shared/widgets/app_top_notification.dart';
import 'package:kiraya_central/shared/widgets/contact_details_sheet.dart';

/// The website's Contact form: a message to the support team.
Future<void> showContactSheet(BuildContext context) async {
  final user = findOrPutController(() => AuthController()).currentUser.value;
  final sent = await showDetailsSheet(
    context,
    title: 'Contact us',
    submitLabel: 'Send message',
    fields: [
      DetailsField('Name', value: user?.name ?? ''),
      DetailsField('Email', value: user?.email ?? '', isEmail: true),
      const DetailsField('Message', lines: 4),
    ],
    onSubmit: (v) async {
      try {
        await ApiClient.instance.post<dynamic>(
          '${AppConfig.instance.mobileApiUrl}/contact',
          data: {'name': v[0].trim(), 'email': v[1].trim(), 'message': v[2].trim()},
        );
        return null;
      } catch (e) {
        return messageFor(e, fallback: 'Could not send your message. Please try again.');
      }
    },
  );
  if (sent && context.mounted) {
    showTopNotification(context, 'Message sent. We will reply by email.');
  }
}
