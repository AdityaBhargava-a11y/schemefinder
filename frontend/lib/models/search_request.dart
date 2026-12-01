/// Exact request payload sent to POST /api/search, plus optional citizen context
/// (marital status, residence area, ration/BPL status) folded into description
/// so backend matching benefits even without schema changes.
class SearchRequest {
  final int age;
  final String gender;
  final String state;
  final String education;
  final String incomeRange;
  final String category;
  final String occupation;
  final bool disability;
  final String maritalStatus;
  final String residenceArea;
  final String bplStatus;
  final String description;
  final String language;

  const SearchRequest({
    required this.age,
    required this.gender,
    required this.state,
    required this.education,
    required this.incomeRange,
    required this.category,
    required this.occupation,
    required this.disability,
    this.maritalStatus = 'single',
    this.residenceArea = 'urban',
    this.bplStatus = 'none',
    required this.description,
    required this.language,
  });

  String get effectiveDescription {
    final extras = <String>[
      if (maritalStatus.trim().isNotEmpty) 'Marital status: $maritalStatus',
      if (residenceArea.trim().isNotEmpty) 'Area: $residenceArea',
      if (bplStatus.trim().isNotEmpty) 'Ration/BPL status: $bplStatus',
    ];

    final trimmedDesc = description.trim();
    if (extras.isEmpty) return trimmedDesc;
    if (trimmedDesc.isEmpty) return extras.join('. ');
    return '$trimmedDesc | ${extras.join('. ')}';
  }

  Map<String, dynamic> toJson() {
    return {
      'age': age,
      'gender': gender,
      'state': state,
      'education': education,
      'income_range': incomeRange,
      'category': category,
      'occupation': occupation,
      'disability': disability,
      'marital_status': maritalStatus,
      'residence_area': residenceArea,
      'bpl_status': bplStatus,
      'description': effectiveDescription,
      'language': language,
    };
  }

  factory SearchRequest.fromJson(Map<String, dynamic> json) {
    return SearchRequest(
      age: (json['age'] as num?)?.toInt() ?? 25,
      gender: json['gender'] as String? ?? 'prefer_not_to_say',
      state: json['state'] as String? ?? 'Rajasthan',
      education: json['education'] as String? ?? '12th_pass',
      incomeRange: json['income_range'] as String? ?? '1-2.5L',
      category: json['category'] as String? ?? 'General',
      occupation: json['occupation'] as String? ?? 'student',
      disability: json['disability'] as bool? ?? false,
      maritalStatus: json['marital_status'] as String? ?? 'single',
      residenceArea: json['residence_area'] as String? ?? 'urban',
      bplStatus: json['bpl_status'] as String? ?? 'none',
      description: json['description'] as String? ?? '',
      language: json['language'] as String? ?? 'en',
    );
  }
}