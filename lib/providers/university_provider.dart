import 'package:flutter/foundation.dart';
import '../models/university.dart';
import '../models/admission_criteria.dart';
import '../services/storage_service.dart';
import '../services/search_service.dart';

class UniversityProvider extends ChangeNotifier {
  final StorageService _storageService = StorageService();
  final SearchService _searchService = SearchService();

  List<University> _universities = [];
  List<University> _searchResults = [];
  String _searchQuery = '';
  University? _selectedUniversity;

  List<University> get universities => _universities;
  List<University> get searchResults =>
      _searchQuery.isEmpty ? _universities : _searchResults;
  String get searchQuery => _searchQuery;
  University? get selectedUniversity => _selectedUniversity;

  List<University> get favorites =>
      _universities.where((u) => u.isFavorite).toList();

  void loadUniversities() {
    _universities = _storageService.getAllUniversities();
    _searchResults = _universities;
    notifyListeners();
  }

  void search(String query) {
    _searchQuery = query;
    if (query.isEmpty) {
      _searchResults = _universities;
    } else {
      _searchResults = _searchService.search(query);
    }
    notifyListeners();
  }

  List<String> getSuggestions(String query) {
    return _searchService.getSuggestions(query);
  }

  void selectUniversity(University? university) {
    _selectedUniversity = university;
    notifyListeners();
  }

  Future<void> addUniversity(University university) async {
    await _storageService.addUniversity(university);
    loadUniversities();
  }

  Future<void> updateUniversity(University university) async {
    await _storageService.updateUniversity(university);
    loadUniversities();
    if (_selectedUniversity?.id == university.id) {
      _selectedUniversity = university;
    }
  }

  Future<void> deleteUniversity(String id) async {
    await _storageService.deleteUniversity(id);
    if (_selectedUniversity?.id == id) {
      _selectedUniversity = null;
    }
    loadUniversities();
  }

  Future<void> toggleFavorite(String id) async {
    await _storageService.toggleFavorite(id);
    loadUniversities();
    if (_selectedUniversity?.id == id) {
      _selectedUniversity = _storageService.getUniversityById(id);
    }
    notifyListeners();
  }

  // Criteria operations
  List<AdmissionCriteria> getCriteriaForUniversity(String universityId) {
    return _storageService.getCriteriaForUniversity(universityId);
  }

  Future<void> addCriteria(AdmissionCriteria criteria) async {
    await _storageService.addCriteria(criteria);
    notifyListeners();
  }

  Future<void> updateCriteria(AdmissionCriteria criteria) async {
    await _storageService.updateCriteria(criteria);
    notifyListeners();
  }

  Future<void> deleteCriteria(String id) async {
    await _storageService.deleteCriteria(id);
    notifyListeners();
  }

  // Recent searches
  Future<void> addRecentSearch(String term, {String? universityId, String userType = 'student'}) async {
    await _storageService.addRecentSearch(term, universityId: universityId, userType: userType);
  }

  void clearSearch() {
    _searchQuery = '';
    _searchResults = _universities;
    notifyListeners();
  }
}
