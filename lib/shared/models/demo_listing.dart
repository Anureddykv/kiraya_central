import 'package:kiraya_central/app/config/app_config.dart';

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
    this.beds = '',
    this.baths = '',
    this.sqft = '',
    this.furnishing = '',
    this.yearBuilt = '',
    this.parking = '',
    this.possession = '',
    this.description = '',
    this.amenities = const [],
    this.images = const [],
    this.videos = const [],
    this.videoLink,
    this.telephone,
    this.isVerified = false,
    this.isNegotiable = false,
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
  final String beds;
  final String baths;
  final String sqft;
  final String furnishing;
  final String yearBuilt;
  final String parking;
  final String possession;
  final String description;
  final List<String> amenities;
  final List<String> videos;
  final String? videoLink;
  final String? telephone;
  final bool isVerified;
  final bool isNegotiable;
  final String? verifiedNote;
  final double? latitude;
  final double? longitude;
  final String? streetAddress;
  final String? state;
  final String? zip;

  /// As the API names it.
  String get type => isSale ? 'sell' : 'rent';

  /// Rent and sale listings are numbered separately, so an id alone is not unique.
  String get key => '$type-$id';

  /// The address, with the city added unless it already says it.
  String get locationLine => [
        if (locality.isNotEmpty) locality,
        if (city.isNotEmpty && !locality.toLowerCase().contains(city.toLowerCase())) city,
      ].join(', ');

  bool get hasPhone =>
      (telephone ?? '').replaceAll(RegExp(r'\D'), '').length >= 10;

  /// The owner's own videos (the API gives their file numbers), then the link.
  List<String> get videoUrls => [
        for (final v in videos) '${AppConfig.instance.baseUrl}/api/files/media/$v',
        if ((videoLink ?? '').isNotEmpty) videoLink!,
      ];

  static const _furnishing = {
    'unfurnished': 'Unfurnished',
    'semi_furnished': 'Semi-furnished',
    'furnished': 'Furnished',
  };

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  String get fullAddress => [
        if (streetAddress != null && streetAddress!.isNotEmpty) streetAddress!,
        if (city.isNotEmpty) city,
        if (state != null && state!.isNotEmpty) state!,
        if (zip != null && zip!.isNotEmpty) 'PIN: $zip',
      ].join(', ');

  static String formatPrice(num price, {bool isSale = false}) {
    if (isSale) {
      // Two decimals at most, without trailing zeros: 1.45 Cr, 65 L.
      String short(num v) =>
          v.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
      if (price >= 10000000) return '₹${short(price / 10000000)} Cr';
      if (price >= 100000) return '₹${short(price / 100000)} L';
    }

    return isSale ? formatRupees(price) : '${formatRupees(price)}/month';
  }

  /// ₹1,25,000
  static String formatRupees(num amount) {
    final str = amount.toInt().toString();
    if (str.length <= 3) return '₹$str';
    final lastThree = str.substring(str.length - 3);
    final remaining = str.substring(0, str.length - 3);
    final formattedRemaining = remaining.replaceAllMapped(
      RegExp(r'(\d+?)(?=(\d{2})+$)'),
      (m) => '${m[1]},',
    );
    return '₹$formattedRemaining,$lastThree';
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
    // Empty when the listing has no photo: the image widget then says so.
    final primaryImage = imageUrls.isNotEmpty ? imageUrls.first : '';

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
    final rawLat = double.tryParse(json['latitude']?.toString() ?? '');
    final rawLng = double.tryParse(json['longitude']?.toString() ?? '');
    final idHash = (json['id']?.toString() ?? '1').hashCode.abs();
    final latitude = rawLat ?? (17.3850 + ((idHash % 100) - 50) * 0.002);
    final longitude = rawLng ?? (78.4867 + (((idHash ~/ 100) % 100) - 50) * 0.002);
    final streetAddress = json['streetAddress']?.toString() ?? json['location']?.toString();
    final state = json['state']?.toString();
    final zip = json['zip']?.toString();

    // Format meta (BHK & Area)
    final bedsRaw = json['beds']?.toString().trim() ?? '';
    final beds = bedsRaw == 'more_than_5' ? '5+' : bedsRaw;
    final areaStr = json['area']?.toString().trim() ?? '';
    final unit = json['sqFootage'] == 'sq_yards' ? 'sq yd' : 'sq ft';
    final bhkText = beds.isNotEmpty ? '$beds BHK' : '';
    final areaText = (areaStr.isNotEmpty && areaStr != '0') ? '$areaStr $unit' : '';
    final metaText = [if (bhkText.isNotEmpty) bhkText, if (areaText.isNotEmpty) areaText].join(' · ');

    // 0 means nobody recorded it.
    String counted(Object? v) => (v == null || '$v' == '0') ? '' : '$v';
    final parkingCount = counted(json['carParking']);
    final from = DateTime.tryParse(json['availableFrom']?.toString() ?? '')?.toUtc();
    final possession = json['readyToMove'] == true
        ? 'Ready to move'
        : from == null
            ? ''
            : 'From ${from.day} ${_months[from.month - 1]} ${from.year}';

    final localityStr = json['locality']?.toString().trim() ?? '';
    final locationStr = json['location']?.toString().trim() ?? '';
    final resolvedLocality = localityStr.isNotEmpty
        ? localityStr
        : (locationStr.isNotEmpty ? locationStr : '');

    final rawFurn = json['furnishing']?.toString().toLowerCase().trim() ?? '';
    var resolvedFurnishing = _furnishing[rawFurn] ?? '';
    final amList = json['amenities'] != null && json['amenities'] is List
        ? (json['amenities'] as List).map((e) => e.toString().toLowerCase()).toList()
        : <String>[];
    if (resolvedFurnishing.isEmpty) {
      if (amList.contains('furnished')) {
        resolvedFurnishing = 'Furnished';
      } else if (amList.contains('semi-furnished') || amList.contains('semi')) {
        resolvedFurnishing = 'Semi-furnished';
      } else {
        resolvedFurnishing = 'Unfurnished';
      }
    }

    var rawTitle = json['title']?.toString().isNotEmpty == true
        ? json['title'].toString()
        : (json['headline']?.toString() ?? '');
    if (rawTitle.toLowerCase().contains(' in ')) {
      final idx = rawTitle.toLowerCase().indexOf(' in ');
      if (idx > 0 && resolvedLocality.isNotEmpty && rawTitle.toLowerCase().contains(resolvedLocality.toLowerCase())) {
        rawTitle = rawTitle.substring(0, idx).trim();
      }
    }

    return DemoListing(
      id: json['id']?.toString() ?? '',
      title: rawTitle,
      locality: resolvedLocality,
      city: json['city']?.toString() ?? '',
      priceLabel: priceText,
      meta: metaText,
      image: primaryImage,
      images: imageUrls,
      badge: isSale ? 'For sale' : 'For rent',
      isSale: isSale,
      beds: beds,
      baths: json['bathroom']?.toString() ?? '',
      sqft: areaText,
      furnishing: resolvedFurnishing,
      yearBuilt: counted(json['constructionYear']),
      parking: parkingCount.isEmpty
          ? ''
          : '$parkingCount ${parkingCount == '1' ? 'space' : 'spaces'}',
      possession: possession,
      description: json['description']?.toString() ?? '',
      amenities: json['amenities'] != null && json['amenities'] is List
          ? (json['amenities'] as List).map((e) => e.toString()).toList()
          : const [],
      videos: videoUrls,
      videoLink: videoLink,
      telephone: telephone,
      isVerified: isVerified,
      isNegotiable: json['priceNegotiable'] == true,
      verifiedNote: verifiedNote,
      latitude: latitude,
      longitude: longitude,
      streetAddress: streetAddress,
      state: state,
      zip: zip,
    );
  }
}
