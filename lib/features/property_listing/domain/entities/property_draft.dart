import 'package:kiraya_central/app/config/app_config.dart';

/// A listing while it is being written. Choices hold what the screen shows;
/// [toFields] turns them into the API's own names and codes.
class PropertyDraft {
  const PropertyDraft({
    this.listingType = forRent,
    this.title = '',
    this.propertyType = 'Apartment',
    this.bhk = '2',
    this.address = '',
    this.postalAddress = '',
    this.city = '',
    this.state = '',
    this.zip = '',
    this.latitude,
    this.longitude,
    this.price = '',
    this.area = '',
    this.areaUnit = 'sq ft',
    this.bathrooms = '',
    this.yearBuilt = '',
    this.furnishing = '',
    this.description = '',
    this.amenityIds = const {},
    this.photos = const [],
    this.videos = const [],
    this.savedPhotos = const {},
    this.savedVideos = const {},
    this.kept = const {},
    this.contactName = '',
    this.contactPhone = '',
  });

  static const forRent = 'For rent';
  static const forSale = 'For sale';

  static const propertyTypes = {
    'Apartment': 'residential_apartment',
    'Villa': 'villa',
    'Penthouse': 'penthouse',
    'House': 'single_family_home',
    'Plot': 'vacant_land',
    'Row house': 'row_house',
    'Studio': 'studio_apartment',
    'Multi-family': 'multi_family_home',
    'Retirement': 'retirement_community',
    'Farmhouse': 'farm_house',
  };
  static const bhkOptions = {
    '1': '1',
    '2': '2',
    '3': '3',
    '4': '4',
    '5': '5',
    '5+': 'more_than_5',
  };
  static const bathroomOptions = ['1', '2', '3', '4', '5', '6'];
  static const areaUnits = {'sq ft': 'sq_feet', 'sq yd': 'sq_yards'};
  static const furnishingOptions = {
    'Furnished': 'furnished',
    'Semi': 'semi_furnished',
    'Unfurnished': 'unfurnished',
  };

  final String listingType;
  final String title;
  final String propertyType;
  final String bhk;
  final String address;
  final String postalAddress;
  final String city;
  final String state;
  final String zip;
  final double? latitude;
  final double? longitude;
  final String price;
  final String area;
  final String areaUnit;
  final String bathrooms;
  final String yearBuilt;
  final String furnishing;
  final String description;
  final Set<int> amenityIds;

  /// Paths of new photos and videos on this phone.
  final List<String> photos;
  final List<String> videos;

  /// What a listing being edited already has on the server: photo id -> address,
  /// and video ids. Taking one out here removes it when the edit is saved.
  final Map<int, String> savedPhotos;
  final Set<int> savedVideos;

  /// Fields set on the website that this form does not show. An edit replaces
  /// the whole listing, so they are sent back as they came.
  final Map<String, String> kept;
  final String contactName;
  final String contactPhone;

  bool get isRent => listingType == forRent;

  /// Land has no rooms, baths or furnishing.
  bool get isPlot => propertyType == 'Plot' && !_isOwnType;

  /// Typed in on the website rather than picked: sent back exactly as it was,
  /// even when it reads like one of [propertyTypes].
  bool get _isOwnType => kept.containsKey('propertyTypeOther');

  static String _digits(String s) => s.replaceAll(RegExp(r'\D'), '');

  /// "₹25,000" as 25000; null for anything but a whole number above zero.
  static int? _whole(String s) {
    final n = int.tryParse(s.replaceAll(RegExp(r'[₹,\s]'), ''));
    return n != null && n > 0 ? n : null;
  }

  /// What still has to be filled in on [step] (1-6), or null. The server checks
  /// the same things; this says so while the field is on screen.
  String? problemIn(int step, {DateTime? now}) {
    String? need(bool ok, String message) => ok ? null : message;
    final year = int.tryParse(yearBuilt.trim()) ?? 0;
    final lastYear = (now ?? DateTime.now()).year + 5;
    return switch (step) {
      1 => need(title.trim().isNotEmpty, 'Give the listing a title'),
      2 => need(address.trim().isNotEmpty, 'Enter the address') ??
          need(city.trim().isNotEmpty, 'Enter the city') ??
          need(state.isNotEmpty, 'Choose the state') ??
          need(RegExp(r'^\d{6}$').hasMatch(zip.trim()), 'Enter a 6-digit PIN code'),
      3 => need(_whole(price) != null, 'Enter the price in whole rupees') ??
          need(_whole(area) != null, 'Enter the area as a whole number') ??
          need(
            year >= 1800 && year <= lastYear,
            'Enter the year it was built (1800 to $lastYear)',
          ),
      5 => need(photos.isNotEmpty || savedPhotos.isNotEmpty, 'Add at least one photo'),
      6 => need(
          _digits(contactPhone).length >= 10,
          'Enter a phone number with at least 10 digits',
        ),
      _ => null,
    };
  }

  Map<String, dynamic> toFields() => {
        'carParking': '0',
        'lifts': '0',
        'contactKind': 'owner',
        'contactPhone': contactPhone.trim(),
        ...kept,
        'type': isRent ? 'rent' : 'sell',
        'typeOfProperty': _isOwnType ? 'other' : propertyTypes[propertyType],
        'headline': title.trim(),
        'description': description.trim(),
        'streetAddress': address.trim(),
        'postalAddress':
            postalAddress.trim().isEmpty ? address.trim() : postalAddress.trim(),
        'city': city.trim(),
        'state': state,
        'zip': zip.trim(),
        // Both or neither: without them the server looks the address up.
        if (latitude != null && longitude != null) ...{
          'latitude': '$latitude',
          'longitude': '$longitude',
        },
        'telephone': contactPhone.trim(),
        'price': '${_whole(price) ?? ''}',
        'area': '${_whole(area) ?? ''}',
        'sqFootage': areaUnits[areaUnit],
        'beds': isPlot ? '' : bhkOptions[bhk] ?? bhk,
        'bathroom': isPlot ? '' : bathrooms,
        'furnishing': isPlot ? '' : furnishingOptions[furnishing] ?? '',
        'constructionYear': yearBuilt.trim(),
        'contactName': contactName.trim(),
        'amenityIds': [for (final id in amenityIds) '$id'],
      };

  PropertyDraft copyWith({
    String? listingType,
    String? title,
    String? propertyType,
    String? bhk,
    String? address,
    String? postalAddress,
    String? city,
    String? state,
    String? zip,
    String? price,
    String? area,
    String? areaUnit,
    String? bathrooms,
    String? yearBuilt,
    String? furnishing,
    String? description,
    Set<int>? amenityIds,
    List<String>? photos,
    List<String>? videos,
    Map<int, String>? savedPhotos,
    Set<int>? savedVideos,
    ({double? lat, double? lng})? pin,
    String? contactName,
    String? contactPhone,
  }) =>
      PropertyDraft(
        listingType: listingType ?? this.listingType,
        title: title ?? this.title,
        propertyType: propertyType ?? this.propertyType,
        bhk: bhk ?? this.bhk,
        address: address ?? this.address,
        postalAddress: postalAddress ?? this.postalAddress,
        city: city ?? this.city,
        state: state ?? this.state,
        zip: zip ?? this.zip,
        latitude: pin == null ? latitude : pin.lat,
        longitude: pin == null ? longitude : pin.lng,
        price: price ?? this.price,
        area: area ?? this.area,
        areaUnit: areaUnit ?? this.areaUnit,
        bathrooms: bathrooms ?? this.bathrooms,
        yearBuilt: yearBuilt ?? this.yearBuilt,
        furnishing: furnishing ?? this.furnishing,
        description: description ?? this.description,
        amenityIds: amenityIds ?? this.amenityIds,
        photos: photos ?? this.photos,
        videos: videos ?? this.videos,
        savedPhotos: savedPhotos ?? this.savedPhotos,
        savedVideos: savedVideos ?? this.savedVideos,
        kept: propertyType == null ? kept : ({...kept}..remove('propertyTypeOther')),
        contactName: contactName ?? this.contactName,
        contactPhone: contactPhone ?? this.contactPhone,
      );

  /// The same draft pinned to [lat], [lng], or unpinned when they are null.
  PropertyDraft pinnedAt(double? lat, double? lng) =>
      copyWith(pin: (lat: lat, lng: lng));

  /// A new listing's draft. Edits are not kept on the phone, so what only an
  /// edit has ([savedPhotos], [savedVideos], [kept]) is left out.
  Map<String, dynamic> toJson() => {
        'listingType': listingType,
        'title': title,
        'propertyType': propertyType,
        'bhk': bhk,
        'address': address,
        'postalAddress': postalAddress,
        'city': city,
        'state': state,
        'zip': zip,
        'latitude': latitude,
        'longitude': longitude,
        'price': price,
        'area': area,
        'areaUnit': areaUnit,
        'bathrooms': bathrooms,
        'yearBuilt': yearBuilt,
        'furnishing': furnishing,
        'description': description,
        'amenityIds': amenityIds.toList(),
        'photos': photos,
        'videos': videos,
        'contactName': contactName,
        'contactPhone': contactPhone,
      };

  factory PropertyDraft.fromJson(Map<String, dynamic> j) {
    String text(String key) => '${j[key] ?? ''}';
    return PropertyDraft(
      listingType: text('listingType'),
      title: text('title'),
      propertyType: text('propertyType'),
      bhk: text('bhk'),
      address: text('address'),
      postalAddress: text('postalAddress'),
      city: text('city'),
      state: text('state'),
      zip: text('zip'),
      latitude: (j['latitude'] as num?)?.toDouble(),
      longitude: (j['longitude'] as num?)?.toDouble(),
      price: text('price'),
      area: text('area'),
      areaUnit: text('areaUnit'),
      bathrooms: text('bathrooms'),
      yearBuilt: text('yearBuilt'),
      furnishing: text('furnishing'),
      description: text('description'),
      amenityIds: {for (final id in j['amenityIds'] as List? ?? const []) id as int},
      photos: [for (final p in j['photos'] as List? ?? const []) '$p'],
      videos: [for (final v in j['videos'] as List? ?? const []) '$v'],
      contactName: text('contactName'),
      contactPhone: text('contactPhone'),
    );
  }

  /// One of my listings, from the API's edit form.
  factory PropertyDraft.fromListing(Map<String, dynamic> data) {
    final form = data['form'] as Map<String, dynamic>? ?? const {};
    String text(String key) => '${form[key] ?? ''}';
    String label(Map<String, String> labels, String code) => labels.entries
        .firstWhere((e) => e.value == code, orElse: () => MapEntry(code, code))
        .key;
    final phone = text('telephone');
    final contactPhone = text('contactPhone');
    return PropertyDraft(
      listingType: text('type') == 'sell' ? forSale : forRent,
      title: text('headline'),
      propertyType: label(propertyTypes, text('typeOfProperty')),
      bhk: label(bhkOptions, text('beds')),
      address: text('streetAddress'),
      // Shown only when it differs; blank follows the address.
      postalAddress:
          text('postalAddress') == text('streetAddress') ? '' : text('postalAddress'),
      city: text('city'),
      state: text('state'),
      zip: text('zip'),
      latitude: double.tryParse(text('latitude')),
      longitude: double.tryParse(text('longitude')),
      price: text('price'),
      area: text('area'),
      areaUnit: label(areaUnits, text('sqFootage')),
      bathrooms: text('bathroom'),
      yearBuilt: text('constructionYear'),
      furnishing: label(furnishingOptions, text('furnishing')),
      description: text('description'),
      amenityIds: {for (final id in data['amenityIds'] as List? ?? const []) id as int},
      savedPhotos: {
        for (final p in data['photos'] as List? ?? const [])
          (p as Map)['id'] as int:
              '${AppConfig.productionUrl}/images/listing/${Uri.encodeComponent('${p['name']}')}',
      },
      savedVideos: {for (final v in data['videos'] as List? ?? const []) (v as Map)['id'] as int},
      kept: {
        for (final key in const [
          'carParking', 'lifts', 'specialOffer', 'reraNumber', 'videoLink',
          'possession', 'availableFrom', 'contactKind', 'contactEmail',
        ])
          if (text(key).isNotEmpty) key: text(key),
        if (!propertyTypes.containsValue(text('typeOfProperty')))
          'propertyTypeOther': text('typeOfProperty'),
        if (form['priceNegotiable'] == true) 'priceNegotiable': 'on',
        if (contactPhone.isNotEmpty && contactPhone != phone) 'contactPhone': contactPhone,
      },
      contactName: text('contactName'),
      contactPhone: phone,
    );
  }
}
