import 'dart:async';
import 'package:material_ui/material_ui.dart';

import '../models/scheme.dart';
import '../models/search_request.dart';
import '../models/search_response.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../translations.dart';

/// Top-level screen states for clean, predictable cross-platform navigation.
enum AppScreen {
  home,
  form,
  loading,
  results,
}

enum SortOption {
  bestMatch,
  nearestDeadline,
}

/// Holds all app state: active screen, language ('en'/'hi'), accessibility font scale,
/// form values, search results, filters, sorting, cold-start server notice, and saved checklists.
class AppProvider extends ChangeNotifier {
  final ApiService _apiService;
  final StorageService _storageService;

  AppProvider({
    ApiService? apiService,
    StorageService? storageService,
  })  : _apiService = apiService ?? ApiService(),
        _storageService = storageService ?? StorageService();

  static const double minFontScale = 0.9;
  static const double maxFontScale = 1.4;
  static const double _fontStep = 0.1;

  AppScreen _currentScreen = AppScreen.home;
  AppScreen get currentScreen => _currentScreen;

  String _language = 'en';
  String get language => _language;

  double _fontScale = 1.0;
  double get fontScale => _fontScale;

  bool get canDecreaseFont => _fontScale > minFontScale + 0.01;
  bool get canIncreaseFont => _fontScale < maxFontScale - 0.01;

  bool _isServerWakingUp = false;
  bool get isServerWakingUp => _isServerWakingUp;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  SearchRequest? _lastRequest;
  SearchRequest? get lastRequest => _lastRequest;

  SearchResponse? _searchResponse;
  SearchResponse? get searchResponse => _searchResponse;

  // Filter & Sort state on Results Screen
  String? _selectedCategory; // null = All
  String? get selectedCategory => _selectedCategory;

  String? _selectedLevel; // null = All, 'Central', 'State'
  String? get selectedLevel => _selectedLevel;

  SortOption _sortOption = SortOption.bestMatch;
  SortOption get sortOption => _sortOption;

  // Cache of ticked documents per scheme ID: { schemeId: { "Aadhaar card", ... } }
  final Map<String, Set<String>> _checkedDocsByScheme = {};

  /// Helper for translated strings.
  String tr(String key, {Map<String, String>? params}) {
    return AppTranslations.t(_language, key, params: params);
  }

  /// Called once on app startup:
  /// 1. Wakes up the backend in the background via GET /api/health
  /// 2. Restores saved language, font scale, last search form, and last results
  Future<void> initialize() async {
    // Fire background health check without blocking UI
    unawaited(_apiService.checkHealth());

    _language = await _storageService.loadLanguage();
    _fontScale = (await _storageService.loadFontScale())
        .clamp(minFontScale, maxFontScale);
    _lastRequest = await _storageService.loadLastRequest();
    _searchResponse = await _storageService.loadLastResponse();

    if (_searchResponse != null) {
      for (final scheme in _searchResponse!.schemes) {
        _checkedDocsByScheme[scheme.id] =
            await _storageService.loadCheckedDocuments(scheme.id);
      }
    }
    notifyListeners();
  }

  Future<void> toggleLanguage() async {
    _language = _language == 'en' ? 'hi' : 'en';
    await _storageService.saveLanguage(_language);
    notifyListeners();
  }

  Future<void> increaseFontScale() async {
    final next = ((_fontScale + _fontStep) * 10).round() / 10;
    _fontScale = next.clamp(minFontScale, maxFontScale);
    notifyListeners();
    await _storageService.saveFontScale(_fontScale);
  }

  Future<void> decreaseFontScale() async {
    final next = ((_fontScale - _fontStep) * 10).round() / 10;
    _fontScale = next.clamp(minFontScale, maxFontScale);
    notifyListeners();
    await _storageService.saveFontScale(_fontScale);
  }

  Future<void> resetFontScale() async {
    _fontScale = 1.0;
    notifyListeners();
    await _storageService.saveFontScale(_fontScale);
  }

  void goToHome() {
    _currentScreen = AppScreen.home;
    _errorMessage = null;
    notifyListeners();
  }

  void goToForm() {
    _currentScreen = AppScreen.form;
    _errorMessage = null;
    notifyListeners();
  }

  void goToSavedResults() {
    if (_searchResponse != null) {
      _currentScreen = AppScreen.results;
      _errorMessage = null;
      notifyListeners();
    }
  }

  void setCategoryFilter(String? category) {
    _selectedCategory = (_selectedCategory == category) ? null : category;
    notifyListeners();
  }

  void setLevelFilter(String? level) {
    _selectedLevel = (_selectedLevel == level) ? null : level;
    notifyListeners();
  }

  void setSortOption(SortOption option) {
    _sortOption = option;
    notifyListeners();
  }

  void resetFilters() {
    _selectedCategory = null;
    _selectedLevel = null;
    _sortOption = SortOption.bestMatch;
    notifyListeners();
  }

  /// Submits the eligibility form to POST /api/search (or mock mode).
  /// Shows a "Server is waking up, please wait" notice if the request exceeds 8 seconds.
  Future<void> submitSearch(SearchRequest request) async {
    _lastRequest = request;
    _errorMessage = null;
    _isServerWakingUp = false;
    _currentScreen = AppScreen.loading;
    notifyListeners();

    final wakeTimer = Timer(const Duration(seconds: 8), () {
      if (_currentScreen == AppScreen.loading) {
        _isServerWakingUp = true;
        notifyListeners();
      }
    });

    try {
      final response = await _apiService.searchSchemes(request);
      wakeTimer.cancel();
      _isServerWakingUp = false;
      _searchResponse = response;
      _selectedCategory = null;
      _selectedLevel = null;
      _sortOption = SortOption.bestMatch;

      // Load saved document checkboxes for each returned scheme
      for (final scheme in response.schemes) {
        _checkedDocsByScheme[scheme.id] =
            await _storageService.loadCheckedDocuments(scheme.id);
      }

      // Persist last search & results
      await _storageService.saveLastSearch(request, response);

      _currentScreen = AppScreen.results;
      notifyListeners();
    } catch (e) {
      wakeTimer.cancel();
      _isServerWakingUp = false;
      _errorMessage = e.toString();
      _currentScreen = AppScreen.results;
      notifyListeners();
    }
  }

  /// Retries the last submitted search request.
  Future<void> retryLastSearch() async {
    if (_lastRequest != null) {
      await submitSearch(_lastRequest!);
    } else {
      goToForm();
    }
  }

  /// Filtered and sorted list of schemes for the Results screen.
  List<Scheme> get filteredSchemes {
    final all = _searchResponse?.schemes ?? const <Scheme>[];
    final filtered = all.where((s) {
      if (_selectedCategory != null &&
          s.category.toLowerCase() != _selectedCategory!.toLowerCase()) {
        return false;
      }
      if (_selectedLevel != null &&
          s.level.toLowerCase() != _selectedLevel!.toLowerCase()) {
        return false;
      }
      return true;
    }).toList();

    filtered.sort((a, b) {
      if (_sortOption == SortOption.bestMatch) {
        return b.matchScore.compareTo(a.matchScore);
      } else {
        // Nearest deadline first; schemes without a deadline go to the bottom.
        final da = a.deadlineDate;
        final db = b.deadlineDate;
        if (da == null && db == null) {
          return b.matchScore.compareTo(a.matchScore);
        }
        if (da == null) return 1;
        if (db == null) return -1;
        return da.compareTo(db);
      }
    });

    return filtered;
  }

  Set<String> getCheckedDocuments(String schemeId) {
    return _checkedDocsByScheme[schemeId] ?? const <String>{};
  }

  Future<void> toggleDocumentTick(String schemeId, String docName) async {
    final current = Set<String>.from(_checkedDocsByScheme[schemeId] ?? {});
    if (current.contains(docName)) {
      current.remove(docName);
    } else {
      current.add(docName);
    }
    _checkedDocsByScheme[schemeId] = current;
    notifyListeners();
    await _storageService.saveCheckedDocuments(schemeId, current);
  }
}