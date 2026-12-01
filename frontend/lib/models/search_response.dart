import 'scheme.dart';

/// Exact success response returned by POST /api/search.
class SearchResponse {
  final String queryId;
  final String generatedAt;
  final List<Scheme> schemes;
  final String disclaimer;

  const SearchResponse({
    required this.queryId,
    required this.generatedAt,
    required this.schemes,
    required this.disclaimer,
  });

  factory SearchResponse.fromJson(Map<String, dynamic> json) {
    final List<Scheme> parsedSchemes = [];
    final rawSchemes = json['schemes'];
    if (rawSchemes is List) {
      for (final item in rawSchemes) {
        if (item is Map<String, dynamic>) {
          parsedSchemes.add(Scheme.fromJson(item));
        } else if (item is Map) {
          parsedSchemes.add(Scheme.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }

    return SearchResponse(
      queryId: json['query_id']?.toString() ?? '',
      generatedAt: json['generated_at']?.toString() ?? '',
      schemes: parsedSchemes,
      disclaimer: json['disclaimer']?.toString() ??
          'Information is fetched live from official websites. Always confirm eligibility and deadlines on the official site before applying.',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'query_id': queryId,
      'generated_at': generatedAt,
      'schemes': schemes.map((s) => s.toJson()).toList(),
      'disclaimer': disclaimer,
    };
  }
}