import 'package:material_ui/material_ui.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/utils/validators.dart';
import 'package:kiraya_central/shared/widgets/app_button.dart';
import 'package:kiraya_central/shared/widgets/app_text_field.dart';

/// A short sheet asking for text, e.g. a name and a phone number. [onSubmit]
/// gets the values in order and returns what went wrong, or null to close it.
/// True once submitted.
Future<bool> showDetailsSheet(
  BuildContext context, {
  required String title,
  required String submitLabel,
  required List<DetailsField> fields,
  required Future<String?> Function(List<String> values) onSubmit,
}) async =>
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => _DetailsSheet(title, submitLabel, fields, onSubmit),
    ) ??
    false;

class DetailsField {
  const DetailsField(
    this.label, {
    this.value = '',
    this.isPhone = false,
    this.isEmail = false,
    this.optional = false,
    this.lines = 1,
  });

  final String label;
  final String value;
  final bool isPhone;
  final bool isEmail;
  final bool optional;
  final int lines;

  String? problemWith(String text) {
    if (text.trim().isEmpty) {
      return optional ? null : 'Please enter your ${label.toLowerCase()}';
    }
    if (isPhone && !Validators.isValidPhone(text)) {
      return 'Please enter a phone number with at least 10 digits';
    }
    return isEmail && !Validators.isValidEmail(text)
        ? 'Please enter a valid email address'
        : null;
  }
}

class _DetailsSheet extends StatefulWidget {
  const _DetailsSheet(this.title, this.submitLabel, this.fields, this.onSubmit);

  final String title;
  final String submitLabel;
  final List<DetailsField> fields;
  final Future<String?> Function(List<String>) onSubmit;

  @override
  State<_DetailsSheet> createState() => _DetailsSheetState();
}

class _DetailsSheetState extends State<_DetailsSheet> {
  late final _inputs = [
    for (final f in widget.fields) TextEditingController(text: f.value),
  ];
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in _inputs) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    String? problem;
    for (final (i, f) in widget.fields.indexed) {
      problem ??= f.problemWith(_inputs[i].text);
    }
    setState(() {
      _error = problem;
      _busy = problem == null;
    });
    if (problem != null) return;
    final failed = await widget.onSubmit([for (final c in _inputs) c.text]);
    if (!mounted) return;
    if (failed == null) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _busy = false;
        _error = failed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          16,
          20,
          16,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.title, style: AppTextStyles.h2),
            const SizedBox(height: 16),
            for (final (i, f) in widget.fields.indexed) ...[
              AppTextField(
                label: f.label,
                controller: _inputs[i],
                maxLines: f.lines,
                keyboardType: f.isPhone
                    ? TextInputType.phone
                    : f.isEmail
                        ? TextInputType.emailAddress
                        : f.lines > 1
                            ? TextInputType.multiline
                            : TextInputType.name,
              ),
              const SizedBox(height: 12),
            ],
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  _error!,
                  style: AppTextStyles.caption.copyWith(color: AppColors.error),
                ),
              ),
            AppButton(
              label: _busy ? 'Sending…' : widget.submitLabel,
              enabled: !_busy,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
