/// Single government scheme returned by the backend.
/// Handles nullable deadlines and optional fields defensively.
class Scheme {
  final String id;
  final String name;
  final String level; // "Central" or "State"
  final String category; // e.g., Education, Agriculture, Women, Health, Pension, Business, Housing
  final String summary;
  final List<String> whyYouQualify;
  final List<String> eligibility;
  final String benefits;
  final String? deadline; // ISO date string "YYYY-MM-DD" or null
  final List<String> documentsRequired;
  final String officialUrl;
  final String sourceDomain;
  final String lastVerified;
  final int matchScore;

  const Scheme({
    required this.id,
    required this.name,
    required this.level,
    required this.category,
    required this.summary,
    required this.whyYouQualify,
    required this.eligibility,
    required this.benefits,
    required this.deadline,
    required this.documentsRequired,
    required this.officialUrl,
    required this.sourceDomain,
    required this.lastVerified,
    required this.matchScore,
  });

  /// True when sourceDomain ends with .gov.in or .nic.in (or equals gov.in/nic.in).
  bool get isOfficialSource {
    final cleaned = sourceDomain.trim().toLowerCase();
    return cleaned == 'gov.in' ||
        cleaned == 'nic.in' ||
        cleaned.endsWith('.gov.in') ||
        cleaned.endsWith('.nic.in');
  }

  /// Parses deadline safely into DateTime, returning null if missing/invalid.
  DateTime? get deadlineDate {
    if (deadline == null || deadline!.trim().isEmpty) return null;
    return DateTime.tryParse(deadline!.trim());
  }

  /// True if deadline exists and is within 15 days from today (including overdue/today).
  bool get isDeadlineUrgent {
    final dt = deadlineDate;
    if (dt == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(dt.year, dt.month, dt.day);
    final diffDays = target.difference(today).inDays;
    return diffDays <= 15;
  }

  Scheme copyWith({
    String? id,
    String? name,
    String? level,
    String? category,
    String? summary,
    List<String>? whyYouQualify,
    List<String>? eligibility,
    String? benefits,
    String? deadline,
    bool clearDeadline = false,
    List<String>? documentsRequired,
    String? officialUrl,
    String? sourceDomain,
    String? lastVerified,
    int? matchScore,
  }) {
    return Scheme(
      id: id ?? this.id,
      name: name ?? this.name,
      level: level ?? this.level,
      category: category ?? this.category,
      summary: summary ?? this.summary,
      whyYouQualify: whyYouQualify ?? this.whyYouQualify,
      eligibility: eligibility ?? this.eligibility,
      benefits: benefits ?? this.benefits,
      deadline: clearDeadline ? null : (deadline ?? this.deadline),
      documentsRequired: documentsRequired ?? this.documentsRequired,
      officialUrl: officialUrl ?? this.officialUrl,
      sourceDomain: sourceDomain ?? this.sourceDomain,
      lastVerified: lastVerified ?? this.lastVerified,
      matchScore: matchScore ?? this.matchScore,
    );
  }

  factory Scheme.fromJson(Map<String, dynamic> json) {
    final rawDeadline = json['deadline'];
    final parsedDeadline = (rawDeadline == null ||
            rawDeadline.toString().trim().isEmpty ||
            rawDeadline.toString().trim().toLowerCase() == 'null')
        ? null
        : rawDeadline.toString().trim();

    return Scheme(
      id: json['id']?.toString() ?? 'unknown-scheme',
      name: json['name']?.toString() ?? 'Unnamed Scheme',
      level: json['level']?.toString() ?? 'Central',
      category: json['category']?.toString() ?? 'Education',
      summary: json['summary']?.toString() ?? '',
      whyYouQualify: _parseStringList(json['why_you_qualify']),
      eligibility: _parseStringList(json['eligibility']),
      benefits: json['benefits']?.toString() ?? '',
      deadline: parsedDeadline,
      documentsRequired: _parseStringList(json['documents_required']),
      officialUrl: json['official_url']?.toString() ?? 'https://www.india.gov.in',
      sourceDomain: json['source_domain']?.toString() ?? '',
      lastVerified: json['last_verified']?.toString() ?? '',
      matchScore: (json['match_score'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'level': level,
      'category': category,
      'summary': summary,
      'why_you_qualify': whyYouQualify,
      'eligibility': eligibility,
      'benefits': benefits,
      'deadline': deadline,
      'documents_required': documentsRequired,
      'official_url': officialUrl,
      'source_domain': sourceDomain,
      'last_verified': lastVerified,
      'match_score': matchScore,
    };
  }

  static List<String> _parseStringList(dynamic value) {
    if (value is List) {
      return value.map((e) => e.toString()).toList();
    }
    return const [];
  }
}