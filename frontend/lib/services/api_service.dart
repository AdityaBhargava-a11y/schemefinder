import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config.dart';
import '../mock_data.dart';
import '../models/search_request.dart';
import '../models/search_response.dart';

/// Custom exception so the UI can show clean backend or network errors.
class ApiException implements Exception {
  final String message;
  const ApiException(this.message);

  @override
  String toString() => message;
}

/// Handles all communication with the FastAPI backend (or mock mode).
class ApiService {
  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  /// Background health check called on app startup to wake cold free-tier servers.
  Future<bool> checkHealth() async {
    if (useMock) return true;
    try {
      final uri = Uri.parse('$apiBaseUrl/api/health');
      final response = await _client.get(uri).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data is Map && data['status'] == 'ok';
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  /// Searches matching government schemes.
  /// - In mock mode: waits 3 seconds and returns tailored mock schemes.
  /// - In live mode: calls POST {BASE}/api/search with a 90-second timeout.
  Future<SearchResponse> searchSchemes(SearchRequest request) async {
    if (useMock) {
      await Future.delayed(const Duration(seconds: 3));
      return buildMockSearchResponse(
        language: request.language,
        request: request,
      );
    }

    final uri = Uri.parse('$apiBaseUrl/api/search');
    try {
      final response = await _client
          .post(
            uri,
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode(request.toJson()),
          )
          .timeout(const Duration(seconds: 90));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          return SearchResponse.fromJson(decoded);
        }
        throw const ApiException('Invalid response format from server.');
      } else {
        // Parse backend error JSON: { "error": "message" }
        String errorMessage = 'Server error (${response.statusCode}). Please try again.';
        try {
          final decoded = jsonDecode(response.body);
          if (decoded is Map && decoded['error'] != null) {
            errorMessage = decoded['error'].toString();
          }
        } catch (_) {}
        throw ApiException(errorMessage);
      }
    } on TimeoutException {
      throw const ApiException(
        'The search took longer than 90 seconds. The server may be busy—please try again.',
      );
    } on ApiException {
      rethrow;
    } catch (e) {
      throw const ApiException(
        'Could not connect to the server ($apiBaseUrl). Check your internet connection and try again.',
      );
    }
  }
}