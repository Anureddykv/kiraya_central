import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/features/property_listing/presentation/controllers/property_listing_controller.dart';
import 'package:kiraya_central/features/search/data/repositories/search_repository_impl.dart';
import 'package:kiraya_central/shared/widgets/app_text_field.dart';

/// The address, with places offered while typing. Picking one fills in the
/// city, state and PIN code and pins the home on the map.
class AddressField extends StatefulWidget {
  const AddressField({super.key, required this.controller});

  final PropertyListingController controller;

  @override
  State<AddressField> createState() => _AddressFieldState();
}

class _AddressFieldState extends State<AddressField> {
  Timer? _typing;
  List<PlaceSuggestion> _offers = const [];

  @override
  void dispose() {
    _typing?.cancel();
    super.dispose();
  }

  void _onChanged(String text) {
    widget.controller.typeAddress(text);
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 300), () async {
      final found = await widget.controller.suggestAddresses(text);
      if (mounted && widget.controller.draft.value.address == text) {
        setState(() => _offers = found);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppTextField(
          label: 'Address',
          hint: 'Start typing the apartment, society or street',
          initialValue: widget.controller.draft.value.address,
          onChanged: _onChanged,
        ),
        for (final place in _offers)
          ListTile(
            dense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 4),
            leading: const Icon(
              Icons.location_on_outlined,
              size: 18,
              color: AppColors.muted,
            ),
            title: Text(place.label, style: AppTextStyles.body14),
            subtitle: place.secondary.isEmpty
                ? null
                : Text(place.secondary, style: AppTextStyles.caption),
            onTap: () {
              FocusScope.of(context).unfocus();
              setState(() => _offers = const []);
              widget.controller.pickAddress(place);
            },
          ),
      ],
    );
  }
}
