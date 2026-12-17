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
    this.images = const [],
    this.videos = const [],
    this.videoLink,
    this.telephone,
    this.isVerified = false,
    this.verifiedNote,
    this.latitude,
    this.longitude,
    this.streetAddress,
    this.state,
    this.zip,
  });

  final String id;
  final String title;
  final String locality;
  final String city;
  final String priceLabel;
  final String meta;
  final String image;
  final List<String> images;
  final String badge;
  final bool isSale;
  final String baths;
  final String sqft;
  final String furnishing;
  final String yearBuilt;
  final String parking;
  final String description;
  final List<String> amenities;
  final List<String> videos;
  final String? videoLink;
  final String? telephone;
  final bool isVerified;
  final String? verifiedNote;
  final double? latitude;
  final double? longitude;
  final String? streetAddress;
  final String? state;
  final String? zip;

  String get locationLine => '$locality, $city';

  String get fullAddress => [
        if (streetAddress != null && streetAddress!.isNotEmpty) streetAddress!,
        if (city.isNotEmpty) city,
        if (state != null && state!.isNotEmpty) state!,
        if (zip != null && zip!.isNotEmpty) 'PIN: $zip',
      ].join(', ');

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
    List<String> imageUrls = [];
    if (rawImages is List) {
      imageUrls = rawImages.map((img) {
        final imgName = img.toString();
        return imgName.startsWith('http')
            ? imgName
            : '${AppConfig.productionUrl}/images/listing/$imgName';
      }).toList();
    }
    final primaryImage = imageUrls.isNotEmpty ? imageUrls.first : AppAssets.kondapur;

    // Format videos
    final rawVideos = json['videos'];
    List<String> videoUrls = [];
    if (rawVideos is List) {
      videoUrls = rawVideos.map((v) => v.toString()).toList();
    }
    final videoLink = json['videoLink']?.toString();

    final isVerified = json['isVerified'] == true ||
        json['isVerified'] == 1 ||
        json['isVerified'].toString().toLowerCase() == 'true';
    final verifiedNote = json['verifiedNote']?.toString();
    final telephone = json['telephone']?.toString();
    final latitude = double.tryParse(json['latitude']?.toString() ?? '');
    final longitude = double.tryParse(json['longitude']?.toString() ?? '');
    final streetAddress = json['streetAddress']?.toString() ?? json['location']?.toString();
    final state = json['state']?.toString();
    final zip = json['zip']?.toString();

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
      image: primaryImage,
      images: imageUrls.isNotEmpty ? imageUrls : [primaryImage],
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
      videos: videoUrls,
      videoLink: videoLink,
      telephone: telephone,
      isVerified: isVerified,
      verifiedNote: verifiedNote,
      latitude: latitude,
      longitude: longitude,
      streetAddress: streetAddress,
      state: state,
      zip: zip,
    );
  }
}
