import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/features/authentication/presentation/controllers/auth_controller.dart';
import 'package:kiraya_central/features/property_details/data/repositories/visit_repository_impl.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';
import 'package:kiraya_central/shared/widgets/app_button.dart';
import 'package:kiraya_central/shared/widgets/app_text_field.dart';

class ScheduleVisitSheet extends StatefulWidget {
  const ScheduleVisitSheet({super.key, required this.listing});

  final DemoListing listing;

  @override
  State<ScheduleVisitSheet> createState() => _ScheduleVisitSheetState();
}

class _ScheduleVisitSheetState extends State<ScheduleVisitSheet> {
  String _date = '';
  String _slot = '';
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final auth = Get.isRegistered<AuthController>() ? Get.find<AuthController>() : null;
    final user = auth?.currentUser.value;
    if (user != null) {
      if (user.name.isNotEmpty) _name.text = user.name;
      if (user.phone.isNotEmpty) _phone.text = user.phone;
      if (user.email != null && user.email!.isNotEmpty) _email.text = user.email!;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dates = List.generate(14, (i) {
      final d = now.add(Duration(days: i));
      return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    });

    final ready = _date.isNotEmpty &&
        _slot.isNotEmpty &&
        _name.text.trim().length >= 2 &&
        _phone.text.trim().replaceAll(RegExp(r'\D'), '').length >= 10;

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
            Row(
              children: [
                Text('Schedule a visit', style: AppTextStyles.h2),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(false),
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
                children: [
                  for (final d in dates)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(_formatDateLabel(d)),
                        selected: _date == d,
                        onSelected: (_) => setState(() => _date = d),
                        selectedColor: AppColors.ink,
                        labelStyle: AppTextStyles.medium14.copyWith(
                          color: _date == d ? AppColors.surface : AppColors.ink,
                        ),
                        backgroundColor: AppColors.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppRadius.sm),
                          side: BorderSide(
                            color: _date == d ? AppColors.ink : AppColors.border,
                          ),
                        ),
                      ),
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
            AppTextField(label: 'Your name', hint: 'Enter full name', controller: _name),
            const SizedBox(height: 12),
            AppTextField(
              label: 'Phone',
              hint: 'Enter 10-digit mobile number',
              controller: _phone,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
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
                      : 'Complete details above',
              enabled: ready && !_sending,
              onPressed: () async {
                setState(() {
                  _sending = true;
                  _error = null;
                });
                try {
                  await VisitRepositoryImpl().requestVisit(
                    widget.listing,
                    name: _name.text.trim(),
                    phone: _phone.text.trim(),
                    date: _date,
                    slot: _slot,
                    email: _email.text.trim().isNotEmpty ? _email.text.trim() : null,
                  );
                  if (!context.mounted) return;
                  Navigator.of(context).pop(true);
                } catch (e) {
                  setState(() {
                    _error = e.toString().replaceAll('Exception: ', '');
                    _sending = false;
                  });
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  String _formatDateLabel(String yyyymmdd) {
    try {
      final parts = yyyymmdd.split('-');
      final dt = DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
      final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
      return '${days[dt.weekday - 1]} ${dt.day} ${months[dt.month - 1]}';
    } catch (_) {
      return yyyymmdd;
    }
  }

  Widget _choice(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.ink : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: selected ? AppColors.ink : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.medium14.copyWith(
            color: selected ? AppColors.surface : AppColors.ink,
          ),
        ),
      ),
    );
  }
}
