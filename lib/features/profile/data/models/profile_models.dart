/// The account's own details, as the server keeps them.
class UserProfile {
  const UserProfile({
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.address,
    required this.city,
    required this.state,
    required this.zip,
  });

  final String firstName;
  final String lastName;
  final String phone;
  final String address;
  final String city;
  final String state;
  final String zip;

  String get name => '$firstName $lastName'.trim();

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
        firstName: '${j['firstName'] ?? ''}',
        lastName: '${j['lastName'] ?? ''}',
        phone: '${j['phone'] ?? ''}',
        address: '${j['address'] ?? ''}',
        city: '${j['city'] ?? ''}',
        state: '${j['state'] ?? ''}',
        zip: '${j['zip'] ?? ''}',
      );

  /// Saving replaces every field, so all of them are always sent.
  Map<String, dynamic> toJson() => {
        'firstName': firstName,
        'lastName': lastName,
        'phone': phone,
        'address': address,
        'city': city,
        'state': state,
        'zip': zip,
      };

  UserProfile copyWith({String? firstName, String? lastName, String? phone}) =>
      UserProfile(
        firstName: firstName ?? this.firstName,
        lastName: lastName ?? this.lastName,
        phone: phone ?? this.phone,
        address: address,
        city: city,
        state: state,
        zip: zip,
      );
}

/// One of my own listings, live or not.
class MyListing {
  const MyListing({
    required this.id,
    required this.type,
    required this.title,
    required this.isLive,
    required this.awaitingPayment,
  });

  final String id;
  final String type;
  final String title;
  final bool isLive;
  final bool awaitingPayment;

  String get status =>
      isLive ? 'Live' : (awaitingPayment ? 'Payment due' : 'Not live');

  factory MyListing.fromJson(Map<String, dynamic> j) => MyListing(
        id: '${j['id']}',
        type: '${j['type']}',
        title: '${j['title'] ?? ''}',
        isLive: j['status'] == 1,
        awaitingPayment: j['awaitingPayment'] == true,
      );
}

/// How many free listings are left, and the fee after that.
class ListingQuota {
  const ListingQuota({
    required this.used,
    required this.limit,
    required this.unlimited,
    required this.canPublishFree,
    required this.feeInr,
  });

  final int used;
  final int limit;
  final bool unlimited;
  final bool canPublishFree;
  final int feeInr;

  String get summary => unlimited
      ? 'Free for your account'
      : canPublishFree
          ? 'Free: you have used $used of $limit free listings'
          : 'You have used your $limit free listings. This one costs ₹$feeInr and goes live once paid.';

  factory ListingQuota.fromJson(Map<String, dynamic> j) {
    final rawLimit = (j['limit'] as num?)?.toInt() ?? 3;
    final limit = rawLimit < 3 ? 3 : rawLimit;
    return ListingQuota(
      used: (j['used'] as num?)?.toInt() ?? 0,
      limit: limit,
      unlimited: j['unlimited'] == true,
      canPublishFree: j['canPublishFree'] == true,
      feeInr: (j['feeInr'] as num?)?.toInt() ?? 400,
    );
  }
}

/// Someone asking to see one of my homes.
class VisitRequest {
  const VisitRequest({
    required this.title,
    required this.name,
    required this.phone,
    required this.when,
    required this.status,
  });

  final String title;
  final String name;
  final String phone;
  final String when;
  final String status;

  factory VisitRequest.fromJson(Map<String, dynamic> j) {
    final day = DateTime.tryParse('${j['preferredOn'] ?? ''}')?.toUtc();
    final slot = '${j['slot'] ?? ''}';
    final status = '${j['status'] ?? 'new'}';
    return VisitRequest(
      title: '${j['listingTitle'] ?? ''}',
      name: '${j['name'] ?? ''}',
      phone: '${j['phone'] ?? ''}',
      when: [
        if (day != null) '${day.day}/${day.month}/${day.year}',
        if (slot.isNotEmpty) slot,
      ].join(', '),
      status: status.isEmpty
          ? ''
          : '${status[0].toUpperCase()}${status.substring(1)}',
    );
  }
}
