import 'package:kiraya_central/app/config/app_config.dart';
import 'package:kiraya_central/core/constants/app_assets.dart';

class DemoListing {
  const DemoListing({
    required this.id,
    required this.title,
    required this.locality,
    required this.city,
    required this.priceLabel,
    required this.meta,
    required this.image,
    required this.badge,
    required this.isSale,
    this.baths = '3',
    this.sqft = '1,500',
    this.furnishing = 'Semi',
    this.yearBuilt = '2020',
    this.parking = '1 space(s)',
    this.description =
        'Located in Kondapur on the high-tension road area.',
    this.amenities = const [
      'Ceiling Fan',
      'Car Parking',
      'Lift',
      'Security',
      'Power Backup',
      'Water Supply',
    ],
  });

  final String id;
  final String title;
  final String locality;
  final String city;
  final String priceLabel;
  final String meta;
  final String image;
  final String badge;
  final bool isSale;
  final String baths;
  final String sqft;
  final String furnishing;
  final String yearBuilt;
  final String parking;
  final String description;
  final List<String> amenities;

  String get locationLine => '$locality, $city';

  static String formatPrice(num price, {bool isSale = false}) {
    if (isSale) {
      if (price >= 10000000) {
        final cr = price / 10000000;
        final formatted = cr % 1 == 0 ? cr.toInt().toString() : cr.toStringAsFixed(1);
        return '₹$formatted Cr';
      } else if (price >= 100000) {
        final l = price / 100000;
        final formatted = l % 1 == 0 ? l.toInt().toString() : l.toStringAsFixed(1);
        return '₹$formatted L';
      }
    }

    final str = price.toInt().toString();
    if (str.length <= 3) {
      return isSale ? '₹$str' : '₹$str/month';
    }
    final lastThree = str.substring(str.length - 3);
    final remaining = str.substring(0, str.length - 3);
    final formattedRemaining = remaining.replaceAllMapped(
      RegExp(r'(\d+?)(?=(\d{2})+$)'),
      (m) => '${m[1]},',
    );
    final formatted = '$formattedRemaining,$lastThree';
    return isSale ? '₹$formatted' : '₹$formatted/month';
  }

  factory DemoListing.fromJson(Map<String, dynamic> json) {
    final rawType = json['type']?.toString().toLowerCase() ?? '';
    final isSale = rawType == 'sell' || rawType == 'sale';

    // Format price with Indian currency rules
    final rawPrice = json['price'];
    String priceText = '';
    if (rawPrice != null && rawPrice.toString().isNotEmpty) {
      final numPrice = num.tryParse(rawPrice.toString());
      if (numPrice != null) {
        priceText = formatPrice(numPrice, isSale: isSale);
      }
    } else if (json['priceLabel'] != null) {
      priceText = json['priceLabel'].toString();
    }

    // Format images
    final rawImages = json['images'];
    String imageUrl = '';
    if (rawImages is List && rawImages.isNotEmpty) {
      final imgName = rawImages.first.toString();
      if (imgName.isNotEmpty) {
        imageUrl = imgName.startsWith('http')
            ? imgName
            : '${AppConfig.productionUrl}/images/listing/$imgName';
      }
    }

    // Format meta (BHK & Area)
    final bedsStr = json['beds']?.toString().trim() ?? '';
    final areaStr = json['area']?.toString().trim() ?? json['sqft']?.toString().trim() ?? '';
    final bhkText = bedsStr.isNotEmpty ? '$bedsStr BHK' : '';
    final areaText = (areaStr.isNotEmpty && areaStr != '0') ? '$areaStr sq ft' : '';
    final metaText = [if (bhkText.isNotEmpty) bhkText, if (areaText.isNotEmpty) areaText].join(' · ');

    final localityStr = json['locality']?.toString().trim() ?? '';
    final locationStr = json['location']?.toString().trim() ?? '';
    final resolvedLocality = localityStr.isNotEmpty
        ? localityStr
        : (locationStr.isNotEmpty ? locationStr : '');

    return DemoListing(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString().isNotEmpty == true
          ? json['title'].toString()
          : (json['headline']?.toString() ?? ''),
      locality: resolvedLocality,
      city: json['city']?.toString() ?? '',
      priceLabel: priceText,
      meta: metaText,
      image: imageUrl,
      badge: isSale ? 'For sale' : 'For rent',
      isSale: isSale,
      baths: json['baths']?.toString() ?? json['bathroom']?.toString() ?? '',
      sqft: areaText,
      furnishing: json['furnishing']?.toString() ?? '',
      yearBuilt: json['constructionYear']?.toString() ?? json['yearBuilt']?.toString() ?? '',
      parking: json['carParking']?.toString() != null && json['carParking'].toString().isNotEmpty
          ? '${json['carParking']} space(s)'
          : '',
      description: json['description']?.toString() ?? '',
      amenities: json['amenities'] != null && json['amenities'] is List
          ? (json['amenities'] as List).map((e) => e.toString()).toList()
          : const [],
    );
  }
}

const demoListings = [
  DemoListing(
    id: '1',
    title: '3 BHK Apartment, Kondapur',
    locality: 'Kondapur',
    city: 'Hyderabad',
    priceLabel: '₹30,000/month',
    meta: '3 BHK · 1,500 sq ft',
    image: AppAssets.kondapur,
    badge: 'For rent',
    isSale: false,
    description: 'Located in Kondapur on the high-tension road area.',
  ),
  DemoListing(
    id: '2',
    title: '3 BHK Apartment, Marredpally',
    locality: 'Marredpally',
    city: 'Hyderabad',
    priceLabel: '₹30,000/month',
    meta: '3 BHK · 1,500 sq ft · Semi-Furnished',
    image: AppAssets.marredpally,
    badge: 'For rent',
    isSale: false,
  ),
  DemoListing(
    id: '3',
    title: '3 BHK Apartment, Maredpally',
    locality: 'Maredpally',
    city: 'Hyderabad',
    priceLabel: '₹30,000/month',
    meta: '3 BHK · 1,800 sq ft · Furnished',
    image: AppAssets.maredpally,
    badge: 'For rent',
    isSale: false,
    sqft: '1,800',
    furnishing: 'Furnished',
  ),
  DemoListing(
    id: '4',
    title: '3 BHK Apartment, Marredpally',
    locality: 'Marredpally',
    city: 'Hyderabad',
    priceLabel: '₹30,000/month',
    meta: '3 BHK · 1,800 sq ft · Semi-Furnished',
    image: AppAssets.marredpally2,
    badge: 'For rent',
    isSale: false,
    sqft: '1,800',
  ),
  DemoListing(
    id: '5',
    title: '2 BHK Apartment, Hitech City',
    locality: 'Hitech City',
    city: 'Hyderabad',
    priceLabel: '₹50,000/month',
    meta: '2 BHK · 1,500 sq ft · Semi-Furnished',
    image: AppAssets.maredpally,
    badge: 'For rent',
    isSale: false,
  ),
  DemoListing(
    id: '6',
    title: '1 BHK Flat, Madhapur',
    locality: 'Madhapur',
    city: 'Hyderabad',
    priceLabel: '₹18,000/month',
    meta: '1 BHK · 650 sq ft · Unfurnished',
    image: AppAssets.madhapur,
    badge: 'For rent',
    isSale: false,
    baths: '1',
    sqft: '650',
    furnishing: 'Unfurnished',
  ),
  DemoListing(
    id: '7',
    title: '2 BHK Apartment, Gachibowli',
    locality: 'Gachibowli',
    city: 'Hyderabad',
    priceLabel: '₹32,000/month',
    meta: '2 BHK · 1,250 sq ft · Semi-Furnished',
    image: AppAssets.gachibowli,
    badge: 'For rent',
    isSale: false,
    baths: '2',
    sqft: '1,250',
  ),
  DemoListing(
    id: '8',
    title: 'Penthouse, Habsiguda',
    locality: 'Habsiguda',
    city: 'Hyderabad',
    priceLabel: '₹10,000/month',
    meta: '1 BHK · 1,000 sq ft · Unfurnished',
    image: AppAssets.habsiguda,
    badge: 'For rent',
    isSale: false,
    baths: '1',
    sqft: '1,000',
    furnishing: 'Unfurnished',
  ),
  DemoListing(
    id: '9',
    title: '2 BHK Apartment, Hyderabad',
    locality: 'Hyderabad',
    city: 'Hyderabad',
    priceLabel: '₹9,000/month',
    meta: '2 BHK · 1,200 sq ft · Unfurnished',
    image: AppAssets.gachibowli,
    badge: 'For rent',
    isSale: false,
    baths: '2',
    sqft: '1,200',
    furnishing: 'Unfurnished',
  ),
  DemoListing(
    id: '10',
    title: '2 BHK Apartment, Bengaluru',
    locality: 'Hemaganga Residency',
    city: 'Bengaluru',
    priceLabel: '₹2,334/month',
    meta: '2 BHK · 1,200 sq ft · Unfurnished',
    image: AppAssets.habsiguda,
    badge: 'For rent',
    isSale: false,
    baths: '2',
    sqft: '1,200',
    furnishing: 'Unfurnished',
  ),
  DemoListing(
    id: 'sale-1',
    title: '3 BHK Premium Apartment, Kondapur',
    locality: 'Kondapur',
    city: 'Hyderabad, Telangana',
    priceLabel: '₹1.45 Cr',
    meta: '3 BHK · 1,850 sq ft',
    image: AppAssets.premiumKondapur,
    badge: 'For sale',
    isSale: true,
    baths: '3',
    sqft: '1,850',
    furnishing: 'Furnished',
    yearBuilt: '2021',
    parking: '2 space(s)',
    description:
        'Fully furnished 3 BHK in a premium gated community: Italian marble living room, dining area, three balconies with city views and designer bathrooms. Clubhouse, pool and gym. Ready to move.',
    amenities: [
      'Air Conditioning',
      'Refrigerator',
      'Swimming Pool',
      'Gym',
      'Clubhouse',
      'Car Parking',
    ],
  ),
];

DemoListing listingById(String id) {
  return demoListings.firstWhere(
    (item) => item.id == id,
    orElse: () => demoListings.first,
  );
}
