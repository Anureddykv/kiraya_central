const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// "14 Mar 2026", or empty when there is no date. The API sends a plain date or
/// a UTC time; either is read as it stands, so no time zone moves the day.
String dayLabel(Object? iso) {
  final d = DateTime.tryParse('${iso ?? ''}');
  return d == null ? '' : '${d.day} ${_months[d.month - 1]} ${d.year}';
}

List<T> _list<T>(Object? items, T Function(Map<String, dynamic>) read) =>
    [for (final j in items as List? ?? const []) read(j as Map<String, dynamic>)];

/// A property Kiraya Central looks after for me.
class ManagedProperty {
  const ManagedProperty({
    required this.id,
    required this.service,
    required this.title,
    required this.address,
    required this.frequency,
    required this.thumbnail,
    required this.updates,
  });

  final String id;

  /// What we do for it, in words.
  final String service;
  final String title;
  final String address;
  final String frequency;
  final String thumbnail;

  /// "3 photos/videos, 1 report", or "No updates yet".
  final String updates;

  factory ManagedProperty.fromJson(Map<String, dynamic> j) {
    final counts = j['updates'] as Map? ?? const {};
    String part(String key, String one, String many) {
      final n = (counts[key] as num?)?.toInt() ?? 0;
      return n == 0 ? '' : '$n ${n == 1 ? one : many}';
    }

    final updates = [
      part('photos', 'photo/video', 'photos/videos'),
      part('reports', 'report', 'reports'),
      part('documents', 'document', 'documents'),
    ].where((p) => p.isNotEmpty).join(', ');
    return ManagedProperty(
      id: '${j['id']}',
      service: j['service'] == 'management' ? 'Property management' : 'Watch your home built',
      title: '${j['title'] ?? ''}',
      address: '${j['address'] ?? ''}',
      frequency: '${j['frequency'] ?? ''}',
      thumbnail: '${j['thumbnail'] ?? ''}',
      updates: updates.isEmpty ? 'No updates yet' : updates,
    );
  }
}

/// A photo or video from a visit.
class ManagedMedia {
  const ManagedMedia({required this.id, required this.isVideo, required this.addedOn, required this.url});

  final String id;
  final bool isVideo;
  final String addedOn;
  final String url;

  factory ManagedMedia.fromJson(Map<String, dynamic> j) => ManagedMedia(
        id: '${j['id']}',
        isVideo: j['kind'] == 'video',
        addedOn: dayLabel(j['addedAt']),
        url: '${j['url']}',
      );
}

class ManagedPropertyDetails {
  const ManagedPropertyDetails({
    required this.property,
    required this.videoLink,
    required this.builder,
    required this.photos,
    required this.media,
  });

  final ManagedProperty property;
  final String videoLink;

  /// The builder's name, company, phone and email: only what is known.
  final Map<String, String> builder;
  final List<String> photos;
  final List<ManagedMedia> media;

  factory ManagedPropertyDetails.fromJson(Map<String, dynamic> j) {
    final property = j['property'] as Map<String, dynamic>;
    final builder = j['builder'] as Map? ?? const {};
    return ManagedPropertyDetails(
      property: ManagedProperty.fromJson(property),
      videoLink: '${property['videoLink'] ?? ''}',
      builder: {
        for (final (label, key) in const [
          ('Name', 'name'),
          ('Company', 'company'),
          ('Phone', 'phone'),
          ('Email', 'email'),
        ])
          if ('${builder[key] ?? ''}'.isNotEmpty) label: '${builder[key]}',
      },
      photos: [for (final p in j['photos'] as List? ?? const []) '$p'],
      media: _list(j['media'], ManagedMedia.fromJson),
    );
  }
}

/// A report as it is listed.
class ReportSummary {
  const ReportSummary({required this.id, required this.title, required this.sharedOn});

  final String id;
  final String title;
  final String sharedOn;

  factory ReportSummary.fromJson(Map<String, dynamic> j) => ReportSummary(
        id: '${j['id']}',
        title: '${j['title'] ?? ''}',
        sharedOn: dayLabel(j['publishedAt']),
      );
}

class PropertyDocument {
  const PropertyDocument({required this.name, required this.addedOn, required this.url});

  final String name;
  final String addedOn;
  final String url;

  factory PropertyDocument.fromJson(Map<String, dynamic> j) => PropertyDocument(
        name: '${j['name'] ?? 'Document'}',
        addedOn: dayLabel(j['addedAt']),
        url: '${j['url']}',
      );
}

typedef ReportPhoto = ({String url, String caption});

/// One published report, with its own fields still as the server sent them.
class PropertyReport {
  const PropertyReport({
    required this.kind,
    required this.title,
    required this.sharedOn,
    required this.propertyTitle,
    required this.address,
    required this.data,
    required this.photos,
  });

  final String kind;
  final String title;
  final String sharedOn;
  final String propertyTitle;
  final String address;
  final Map<String, dynamic> data;
  final List<ReportPhoto> photos;

  factory PropertyReport.fromJson(Map<String, dynamic> j) {
    final property = j['property'] as Map? ?? const {};
    return PropertyReport(
      kind: '${j['kind']}',
      title: '${j['title'] ?? ''}',
      sharedOn: dayLabel(j['publishedAt']),
      propertyTitle: '${property['title'] ?? ''}',
      address: '${property['address'] ?? ''}',
      data: j['data'] as Map<String, dynamic>? ?? const {},
      photos: _list(j['photos'], (p) => (url: '${p['url']}', caption: '${p['caption'] ?? ''}')),
    );
  }
}
