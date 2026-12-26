import 'package:material_ui/material_ui.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/constants/app_strings.dart';
import 'package:kiraya_central/core/errors/error_handler.dart';
import 'package:kiraya_central/features/services/data/repositories/rent_estimate_repository_impl.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';
import 'package:kiraya_central/shared/widgets/app_app_bar.dart';
import 'package:kiraya_central/shared/widgets/app_button.dart';
import 'package:kiraya_central/shared/widgets/app_dropdown.dart';
import 'package:kiraya_central/shared/widgets/app_text_field.dart';
import 'package:kiraya_central/shared/widgets/loaded_view.dart';

class RentEstimateScreen extends StatelessWidget {
  const RentEstimateScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColors.background,
        appBar: const AppAppBar(title: AppStrings.rentEstimate),
        body: LoadedView(
          load: RentEstimateRepositoryImpl().getChoices,
          builder: (_, choices) => _EstimateForm(cities: choices.$1, furnishings: choices.$2),
        ),
      );
}

class _EstimateForm extends StatefulWidget {
  const _EstimateForm({required this.cities, required this.furnishings});

  final List<String> cities;
  final List<String> furnishings;

  @override
  State<_EstimateForm> createState() => _EstimateFormState();
}

class _EstimateFormState extends State<_EstimateForm> {
  final _repository = RentEstimateRepositoryImpl();
  final _area = TextEditingController();
  String _city = '';
  List<String> _areas = const [];
  String _size = '';
  String _bhk = '';
  String _furnishing = '';
  bool _busy = false;
  String? _error;
  RentEstimate? _result;

  @override
  void dispose() {
    _area.dispose();
    super.dispose();
  }

  Future<void> _chooseCity(String city) async {
    _area.clear();
    setState(() {
      _city = city;
      _areas = const [];
      _error = null;
    });
    try {
      final areas = await _repository.getAreas(city);
      if (mounted && _city == city) setState(() => _areas = areas);
    } catch (e) {
      if (mounted && _city == city) {
        setState(() {
          // So that choosing the city again tries again.
          _city = '';
          _error = messageFor(e, fallback: 'Could not load the areas. Choose the city again.');
        });
      }
    }
  }

  Future<void> _estimate() async {
    FocusScope.of(context).unfocus();
    final size = int.tryParse(_size.replaceAll(RegExp(r'[,\s]'), '')) ?? 0;
    // The same rules as the server's, so a mistake never costs a trip.
    final problem = _city.isEmpty
        ? 'Choose the city'
        : !_areas.contains(_area.text)
            ? 'Choose an area from the list'
            : size < 100 || size > 100000
                ? 'Enter the size in square feet (100 or more)'
                : _bhk.isEmpty
                    ? 'Choose the BHK'
                    : _furnishing.isEmpty
                        ? 'Choose the furnishing'
                        : null;
    setState(() {
      _error = problem;
      _busy = problem == null;
    });
    if (problem != null) return;
    try {
      final result = await _repository.estimate(
        city: _city,
        area: _area.text,
        size: size,
        bhk: int.parse(_bhk),
        furnishing: _furnishing,
      );
      if (mounted) setState(() => _result = result);
    } catch (e) {
      if (mounted) {
        setState(() => _error = messageFor(e, fallback: 'Could not make an estimate. Please try again.'));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
      children: [
        Text(
          'Tell us about the home and we will estimate its monthly rent. You get one free estimate a day.',
          style: AppTextStyles.muted14,
        ),
        const SizedBox(height: 20),
        AppDropdown(
          label: 'City',
          value: _city,
          options: widget.cities,
          onChanged: _chooseCity,
        ),
        const SizedBox(height: 20),
        Text('Area', style: AppTextStyles.medium14),
        const SizedBox(height: 8),
        // Hundreds of areas: typing narrows the list.
        DropdownMenu<String>(
          key: ValueKey(_areas.length),
          controller: _area,
          enabled: _areas.isNotEmpty,
          enableFilter: true,
          requestFocusOnTap: true,
          expandedInsets: EdgeInsets.zero,
          menuHeight: 280,
          menuStyle: const MenuStyle(
            backgroundColor: WidgetStatePropertyAll(AppColors.surface),
          ),
          hintText: _city.isEmpty
              ? 'Choose the city first'
              : _areas.isEmpty
                  ? 'Loading…'
                  : 'Start typing the area',
          textStyle: AppTextStyles.body14.copyWith(color: AppColors.ink),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: AppColors.surface,
            hintStyle: AppTextStyles.muted14,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              borderSide: const BorderSide(color: AppColors.focusBorder),
            ),
          ),
          dropdownMenuEntries: [
            for (final a in _areas)
              DropdownMenuEntry(
                value: a,
                label: a,
                style: MenuItemButton.styleFrom(
                  foregroundColor: AppColors.ink,
                  backgroundColor: AppColors.surface,
                ),
              ),
          ],
        ),
        const SizedBox(height: 20),
        AppTextField(
          label: 'Size (sq ft)',
          hint: '1200',
          keyboardType: TextInputType.number,
          onChanged: (v) => _size = v,
        ),
        const SizedBox(height: 20),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AppDropdown(
                label: 'BHK',
                value: _bhk,
                options: const ['1', '2', '3', '4', '5'],
                onChanged: (v) => setState(() => _bhk = v),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppDropdown(
                label: 'Furnishing',
                value: _furnishing,
                options: widget.furnishings,
                onChanged: (v) => setState(() => _furnishing = v),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              _error!,
              style: AppTextStyles.caption.copyWith(color: AppColors.error),
            ),
          ),
        AppButton(
          label: _busy ? 'Estimating…' : 'Estimate the rent',
          enabled: !_busy,
          onPressed: _estimate,
        ),
        if (result != null) ...[
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Estimated rent', style: AppTextStyles.muted14),
                const SizedBox(height: 4),
                Text(DemoListing.formatPrice(result.rent), style: AppTextStyles.h1),
                if (result.reasoning.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(result.reasoning, style: AppTextStyles.body14),
                ],
                const SizedBox(height: 8),
                Text('An estimate, not a valuation.', style: AppTextStyles.caption),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
