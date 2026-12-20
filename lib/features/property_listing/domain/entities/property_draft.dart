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

  /// Paths of the photos on this phone.
  final List<String> photos;
  final String contactName;
  final String contactPhone;

  bool get isRent => listingType == forRent;

  /// Land has no rooms, baths or furnishing.
  bool get isPlot => propertyType == 'Plot';

  static String _digits(String s) => s.replaceAll(RegExp(r'\D'), '');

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
      3 => need((int.tryParse(_digits(price)) ?? 0) > 0, 'Enter the price in rupees') ??
          need((int.tryParse(_digits(area)) ?? 0) > 0, 'Enter the area') ??
          need(
            year >= 1800 && year <= lastYear,
            'Enter the year it was built (1800 to $lastYear)',
          ),
      5 => need(photos.isNotEmpty, 'Add at least one photo'),
      6 => need(
          _digits(contactPhone).length >= 10,
          'Enter a phone number with at least 10 digits',
        ),
      _ => null,
    };
  }

  Map<String, dynamic> toFields() => {
        'type': isRent ? 'rent' : 'sell',
        'typeOfProperty': propertyTypes[propertyType],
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
        'price': _digits(price),
        'area': _digits(area),
        'sqFootage': areaUnits[areaUnit],
        'beds': isPlot ? '' : bhkOptions[bhk] ?? '',
        'bathroom': isPlot ? '' : bathrooms,
        'furnishing': isPlot ? '' : furnishingOptions[furnishing] ?? '',
        'constructionYear': yearBuilt.trim(),
        'carParking': '0',
        'lifts': '0',
        'contactKind': 'owner',
        'contactName': contactName.trim(),
        'contactPhone': contactPhone.trim(),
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
        latitude: latitude,
        longitude: longitude,
        price: price ?? this.price,
        area: area ?? this.area,
        areaUnit: areaUnit ?? this.areaUnit,
        bathrooms: bathrooms ?? this.bathrooms,
        yearBuilt: yearBuilt ?? this.yearBuilt,
        furnishing: furnishing ?? this.furnishing,
        description: description ?? this.description,
        amenityIds: amenityIds ?? this.amenityIds,
        photos: photos ?? this.photos,
        contactName: contactName ?? this.contactName,
        contactPhone: contactPhone ?? this.contactPhone,
      );

  /// The same draft pinned to [lat], [lng], or unpinned when they are null.
  PropertyDraft pinnedAt(double? lat, double? lng) =>
      PropertyDraft.fromJson({...toJson(), 'latitude': lat, 'longitude': lng});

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
      contactName: text('contactName'),
      contactPhone: text('contactPhone'),
    );
  }
}
