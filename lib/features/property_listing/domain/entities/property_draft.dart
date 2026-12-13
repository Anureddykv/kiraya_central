class PropertyDraft {
  const PropertyDraft({
    this.listingType = 'For rent',
    this.propertyType = 'Apartment',
    this.bhk = '3',
    this.city = 'Hyderabad',
    this.locality = '',
    this.monthlyRent = '',
    this.areaSqFt = '',
    this.bathrooms = '',
    this.furnishing = 'Semi',
    this.description = '',
    this.amenities = const {'Parking', 'Lift'},
    this.photos = const [],
    this.contactName = '',
    this.contactPhone = '',
  });

  final String listingType;
  final String propertyType;
  final String bhk;
  final String city;
  final String locality;
  final String monthlyRent;
  final String areaSqFt;
  final String bathrooms;
  final String furnishing;
  final String description;
  final Set<String> amenities;
  final List<String> photos;
  final String contactName;
  final String contactPhone;

  String get summaryTitle {
    final loc = locality.trim().isEmpty ? city : locality.trim();
    return '$bhk BHK, $loc';
  }

  String get formattedPrice {
    final trimmed = monthlyRent.trim();
    if (trimmed.isEmpty) return '—';
    return listingType == 'For rent' ? '₹$trimmed/month' : '₹$trimmed';
  }

  PropertyDraft copyWith({
    String? listingType,
    String? propertyType,
    String? bhk,
    String? city,
    String? locality,
    String? monthlyRent,
    String? areaSqFt,
    String? bathrooms,
    String? furnishing,
    String? description,
    Set<String>? amenities,
    List<String>? photos,
    String? contactName,
    String? contactPhone,
  }) {
    return PropertyDraft(
      listingType: listingType ?? this.listingType,
      propertyType: propertyType ?? this.propertyType,
      bhk: bhk ?? this.bhk,
      city: city ?? this.city,
      locality: locality ?? this.locality,
      monthlyRent: monthlyRent ?? this.monthlyRent,
      areaSqFt: areaSqFt ?? this.areaSqFt,
      bathrooms: bathrooms ?? this.bathrooms,
      furnishing: furnishing ?? this.furnishing,
      description: description ?? this.description,
      amenities: amenities ?? this.amenities,
      photos: photos ?? this.photos,
      contactName: contactName ?? this.contactName,
      contactPhone: contactPhone ?? this.contactPhone,
    );
  }
}
