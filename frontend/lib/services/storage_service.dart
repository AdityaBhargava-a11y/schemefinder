import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/search_request.dart';
import '../models/search_response.dart';

/// Persists language choice, font scale, last search form + results, and document checklist ticks.
class StorageService {
  static const String _keyLanguage = 'sf_language';
  static const String _keyFontScale = 'sf_font_scale';
  static const String _keyLastRequest = 'sf_last_request';
  static const String _keyLastResponse = 'sf_last_response';
  static const String _keyDocChecklistPrefix = 'sf_docs_';

  Future<String> loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyLanguage) ?? 'en';
  }

  Future<void> saveLanguage(String lang) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLanguage, lang);
  }

  Future<double> loadFontScale() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_keyFontScale) ?? 1.0;
  }

  Future<void> saveFontScale(double scale) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keyFontScale, scale);
  }

  Future<void> saveLastSearch(SearchRequest request, SearchResponse response) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLastRequest, jsonEncode(request.toJson()));
    await prefs.setString(_keyLastResponse, jsonEncode(response.toJson()));
  }

  Future<SearchRequest?> loadLastRequest() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyLastRequest);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return SearchRequest.fromJson(decoded);
      }
    } catch (_) {}
    return null;
  }

  Future<SearchResponse?> loadLastResponse() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyLastResponse);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return SearchResponse.fromJson(decoded);
      }
    } catch (_) {}
    return null;
  }

  /// Loads saved ticked document indices for a specific scheme ID.
  Future<Set<String>> loadCheckedDocuments(String schemeId) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('$_keyDocChecklistPrefix$schemeId') ?? const [];
    return list.toSet();
  }

  /// Saves ticked document names for a specific scheme ID.
  Future<void> saveCheckedDocuments(String schemeId, Set<String> checkedDocs) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('$_keyDocChecklistPrefix$schemeId', checkedDocs.toList());
  }
}