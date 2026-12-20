import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/utils/validators.dart';
import 'package:kiraya_central/features/authentication/presentation/controllers/auth_controller.dart';
import 'package:kiraya_central/features/property_details/data/repositories/visit_repository_impl.dart';
import 'package:kiraya_central/features/property_details/presentation/controllers/property_details_controller.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';
import 'package:kiraya_central/shared/widgets/app_button.dart';
import 'package:kiraya_central/shared/widgets/app_text_field.dart';

/// Asks for a day, a part of the day and how to reach the visitor, then sends
/// it to the owner. Closes with `true` once sent.
class ScheduleVisitSheet extends StatefulWidget {
  const ScheduleVisitSheet({super.key, required this.listing, required this.details});

  final DemoListing listing;
  final PropertyDetailsController details;

  @override
  State<ScheduleVisitSheet> createState() => _ScheduleVisitSheetState();
}

class _ScheduleVisitSheetState extends State<ScheduleVisitSheet> {
  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  final _dates = PropertyDetailsController.visitDates();
  final _user = Get.isRegistered<AuthController>()
      ? Get.find<AuthController>().currentUser.value
      : null;
  late final _name = TextEditingController(text: _user?.name);
  late final _phone = TextEditingController(text: _user?.phone);

  DateTime? _date;
  String? _slot;
  String? _error;
  bool _sending = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final problem = _name.text.trim().length < 2
        ? 'Please enter your name'
        : !Validators.isValidPhone(_phone.text)
            ? 'Please enter a phone number with at least 10 digits'
            : null;
    setState(() => _error = problem);
    if (problem != null) return;
    setState(() => _sending = true);
    final failed = await widget.details.requestVisit(
      widget.listing,
      name: _name.text,
      phone: _phone.text,
      date: _date!,
      slot: _slot!,
      email: _user?.email,
    );
    if (!mounted) return;
    if (failed == null) {
      Navigator.of(context).pop(true);
    } else {
      setState(() {
        _sending = false;
        _error = failed;
      });
    }
  }

  Widget _choice(String label, bool selected, VoidCallback onTap) => ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        onSelected: (_) => onTap(),
        selectedColor: AppColors.ink,
        backgroundColor: AppColors.surface,
        labelStyle: AppTextStyles.medium14
            .copyWith(color: selected ? AppColors.surface : AppColors.ink),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          side: BorderSide(color: selected ? AppColors.ink : AppColors.border),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final ready = _date != null && _slot != null;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text('Schedule a visit', style: AppTextStyles.h2)),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, size: 20, color: AppColors.muted),
                ),
              ],
            ),
            const Divider(height: 1, color: AppColors.border),
            const SizedBox(height: 16),
            Text('Choose a date', style: AppTextStyles.medium14),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                spacing: 8,
                children: [
                  for (final d in _dates)
                    _choice(
                      '${_days[d.weekday - 1]} ${d.day}',
                      _date == d,
                      () => setState(() => _date = d),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text('Choose a time', style: AppTextStyles.medium14),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final slot in visitSlots.entries)
                  _choice(
                    slot.value,
                    _slot == slot.key,
                    () => setState(() => _slot = slot.key),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            AppTextField(label: 'Your name', hint: 'Full name', controller: _name),
            const SizedBox(height: 12),
            AppTextField(
              label: 'Phone',
              hint: '10-digit mobile',
              controller: _phone,
              keyboardType: TextInputType.phone,
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: AppTextStyles.caption.copyWith(color: AppColors.error),
              ),
            ],
            const SizedBox(height: 20),
            AppButton(
              label: _sending
                  ? 'Sending…'
                  : ready
                      ? 'Request visit'
                      : 'Select date and time',
              enabled: ready && !_sending,
              onPressed: _send,
            ),
          ],
        ),
      ),
    );
  }
}
