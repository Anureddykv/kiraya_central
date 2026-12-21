import 'package:material_ui/material_ui.dart';
import 'package:kiraya_central/app/config/app_config.dart';
import 'package:kiraya_central/app/theme/app_colors.dart';
import 'package:kiraya_central/app/theme/app_text_styles.dart';
import 'package:kiraya_central/core/network/api_client.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';

/// Schools, hospitals, transport and shops around a home. Shows nothing until
/// there is something to show: not every home is on the map, and the page is
/// complete without it.
class NearbyPlaces extends StatefulWidget {
  const NearbyPlaces({super.key, required this.listing});

  final DemoListing listing;

  @override
  State<NearbyPlaces> createState() => _NearbyPlacesState();
}

class _NearbyPlacesState extends State<NearbyPlaces> {
  static const _icons = {
    'School': Icons.school_outlined,
    'Hospital': Icons.local_hospital_outlined,
    'Pharmacy': Icons.local_pharmacy_outlined,
    'Transport': Icons.directions_transit_outlined,
    'Market': Icons.storefront_outlined,
    'Bank': Icons.account_balance_outlined,
  };

  List<Map<String, dynamic>> _places = const [];

  @override
  void initState() {
    super.initState();
    if (widget.listing.latitude != null) _load();
  }

  Future<void> _load() async {
    try {
      final res = await ApiClient.instance.get<Map<String, dynamic>>(
        '${AppConfig.instance.mobileApiUrl}/listings/${widget.listing.type}/${widget.listing.id}/nearby',
      );
      if (!mounted) return;
      setState(() => _places = (res.data?['items'] as List? ?? const []).cast());
    } catch (_) {
      // Nothing to show.
    }
  }

  static String _distance(Object? metres) {
    final m = (metres as num?)?.toInt() ?? 0;
    return m < 1000 ? '${(m / 10).round() * 10} m' : '${(m / 1000).toStringAsFixed(1)} km';
  }

  @override
  Widget build(BuildContext context) {
    if (_places.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("What's nearby", style: AppTextStyles.h3),
          const SizedBox(height: 8),
          for (final place in _places)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  Icon(
                    _icons[place['category']] ?? Icons.place_outlined,
                    size: 18,
                    color: AppColors.muted,
                    semanticLabel: '${place['category']}',
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${place['name']}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.body14,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(_distance(place['metres']), style: AppTextStyles.muted14),
                ],
              ),
            ),
          const SizedBox(height: 4),
          Text('Straight-line distance, from OpenStreetMap.', style: AppTextStyles.caption),
        ],
      ),
    );
  }
}
