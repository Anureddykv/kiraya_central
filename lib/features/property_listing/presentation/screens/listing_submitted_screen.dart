import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/router/route_paths.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/features/profile/presentation/controllers/profile_controller.dart';
import 'package:kiraya_central/features/property_listing/presentation/controllers/property_listing_controller.dart';
import 'package:kiraya_central/shared/widgets/app_button.dart';

/// The listing is saved: it is live, or it waits for the listing fee.
class ListingSubmittedScreen extends StatefulWidget {
  const ListingSubmittedScreen({super.key});

  @override
  State<ListingSubmittedScreen> createState() => _ListingSubmittedScreenState();
}

class _ListingSubmittedScreenState extends State<ListingSubmittedScreen> {
  final _controller = findOrPutController(() => PropertyListingController());
  final _profile = findOrPutController(() => ProfileController());
  PaymentResult? _payment;

  /// Read once: the controller forgets it on leaving or signing out, and an
  /// unpaid listing must not turn into "live" on the way.
  late final _listing = _controller.created.value;

  Future<void> _pay() async {
    final listing = _listing!;
    final result = await _controller.payFee(listing.type, listing.id);
    if (mounted) setState(() => _payment = result);
  }

  void _done() {
    _controller.resetDraft();
    context.go(RoutePaths.home);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Obx(() {
            final listing = _listing;
            final confirming = _payment?.pending ?? false;
            final due = (listing?.requiresPayment ?? false) && _payment?.paid != true && !confirming;
            final fee = _profile.quota.value?.feeInr ?? 0;
            return Column(
              children: [
                const Spacer(),
                Container(
                  width: 64,
                  height: 64,
                  decoration: const BoxDecoration(
                    color: AppColors.photoFallback,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    due
                        ? Icons.currency_rupee
                        : confirming
                            ? Icons.hourglass_empty
                            : Icons.check,
                    size: 28,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  due
                      ? 'One step left'
                      : confirming
                          ? 'Confirming your payment'
                          : 'Your listing is live',
                  style: AppTextStyles.h2,
                ),
                const SizedBox(height: 8),
                Text(
                  _payment?.message ??
                      (due
                          ? 'Your listing is saved. Pay the listing fee to publish it. '
                              'You can also do this later from your profile.'
                          : 'People searching on Kiraya Central can see it now.'),
                  textAlign: TextAlign.center,
                  style: AppTextStyles.muted14,
                ),
                for (final skipped in listing?.skippedFiles ?? const <String>[])
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Not added: $skipped',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.caption.copyWith(color: AppColors.error),
                    ),
                  ),
                const SizedBox(height: 24),
                if (due) ...[
                  AppButton(
                    label: _controller.isPaying.value
                        ? 'Opening payment…'
                        : fee > 0
                            ? 'Pay ₹$fee'
                            : 'Pay the listing fee',
                    enabled: !_controller.isPaying.value,
                    onPressed: _pay,
                  ),
                  const SizedBox(height: 12),
                ],
                AppButton(
                  label: due ? 'Pay later' : 'Done',
                  variant: due ? AppButtonVariant.outline : AppButtonVariant.primary,
                  enabled: !_controller.isPaying.value,
                  onPressed: _done,
                ),
                const Spacer(),
              ],
            );
          }),
        ),
      ),
    );
  }
}
