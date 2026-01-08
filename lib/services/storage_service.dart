import 'package:hive_flutter/hive_flutter.dart';
import '../models/university.dart';
import '../models/admission_criteria.dart';
import '../models/app_settings.dart';
import '../models/recent_search.dart';

class StorageService {
  static const String _universityBoxName = 'universities';
  static const String _criteriaBoxName = 'criteria';
  static const String _settingsBoxName = 'settings';
  static const String _recentSearchBoxName = 'recent_searches';

  late Box<University> _universityBox;
  late Box<AdmissionCriteria> _criteriaBox;
  late Box<AppSettings> _settingsBox;
  late Box<RecentSearch> _recentSearchBox;

  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  Future<void> init() async {
    await Hive.initFlutter();

    // Register adapters
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(AdmissionCriteriaAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(UniversityAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(AppSettingsAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(RecentSearchAdapter());
    }

    // Open boxes
    _universityBox = await Hive.openBox<University>(_universityBoxName);
    _criteriaBox = await Hive.openBox<AdmissionCriteria>(_criteriaBoxName);
    _settingsBox = await Hive.openBox<AppSettings>(_settingsBoxName);
    _recentSearchBox = await Hive.openBox<RecentSearch>(_recentSearchBoxName);

    // Initialize settings if empty
    if (_settingsBox.isEmpty) {
      await _settingsBox.put('settings', AppSettings());
    }

    // Seed sample data if empty
    if (_universityBox.isEmpty) {
      await _seedSampleData();
    }
  }

  // ============ University CRUD Operations ============

  List<University> getAllUniversities() {
    return _universityBox.values.toList();
  }

  University? getUniversityById(String id) {
    try {
      return _universityBox.values.firstWhere((u) => u.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<void> addUniversity(University university) async {
    await _universityBox.put(university.id, university);
  }

  Future<void> updateUniversity(University university) async {
    university.updatedAt = DateTime.now();
    await _universityBox.put(university.id, university);
  }

  Future<void> deleteUniversity(String id) async {
    await _universityBox.delete(id);
    // Also delete associated criteria
    final criteriaToDelete = _criteriaBox.values
        .where((c) => c.universityId == id)
        .toList();
    for (final criteria in criteriaToDelete) {
      await _criteriaBox.delete(criteria.id);
    }
  }

  Future<void> toggleFavorite(String id) async {
    final university = getUniversityById(id);
    if (university != null) {
      university.isFavorite = !university.isFavorite;
      await updateUniversity(university);
    }
  }

  List<University> getFavorites() {
    return _universityBox.values.where((u) => u.isFavorite).toList();
  }

  // ============ Criteria CRUD Operations ============

  List<AdmissionCriteria> getCriteriaForUniversity(String universityId) {
    return _criteriaBox.values
        .where((c) => c.universityId == universityId)
        .toList()
      ..sort((a, b) => b.weight.compareTo(a.weight));
  }

  Future<void> addCriteria(AdmissionCriteria criteria) async {
    await _criteriaBox.put(criteria.id, criteria);
  }

  Future<void> updateCriteria(AdmissionCriteria criteria) async {
    await _criteriaBox.put(criteria.id, criteria);
  }

  Future<void> deleteCriteria(String id) async {
    await _criteriaBox.delete(id);
  }

  // ============ Settings Operations ============

  AppSettings getSettings() {
    return _settingsBox.get('settings') ?? AppSettings();
  }

  Future<void> updateSettings(AppSettings settings) async {
    await _settingsBox.put('settings', settings);
  }

  String getAdminPin() {
    return getSettings().counselorPIN;
  }

  bool verifyPin(String pin) {
    return getAdminPin() == pin;
  }

  Future<void> setAdminPin(String newPin) async {
    final settings = getSettings();
    await updateSettings(settings.copyWith(counselorPIN: newPin));
  }

  String getLanguage() {
    return getSettings().language;
  }

  Future<void> setLanguage(String languageCode) async {
    final settings = getSettings();
    await updateSettings(settings.copyWith(language: languageCode));
  }

  // ============ Recent Searches Operations ============

  List<RecentSearch> getRecentSearches({int limit = 10}) {
    final searches = _recentSearchBox.values.toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return searches.take(limit).toList();
  }

  Future<void> addRecentSearch(String searchTerm, {String? universityId, String userType = 'student'}) async {
    final id = DateTime.now().millisecondsSinceEpoch;
    final search = RecentSearch(
      id: id,
      searchTerm: searchTerm,
      universityId: universityId,
      userType: userType,
    );
    await _recentSearchBox.put(id.toString(), search);

    // Keep only last 20 searches
    if (_recentSearchBox.length > 20) {
      final allSearches = _recentSearchBox.values.toList()
        ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
      for (int i = 0; i < _recentSearchBox.length - 20; i++) {
        await _recentSearchBox.delete(allSearches[i].id.toString());
      }
    }
  }

  Future<void> clearRecentSearches() async {
    await _recentSearchBox.clear();
  }

  // ============ Sample Data ============

  Future<void> _seedSampleData() async {
    final sampleUniversities = [
      University(
        id: '1',
        name: 'Harvard University',
        location: 'Cambridge, Massachusetts',
        website: 'https://www.harvard.edu',
      ),
      University(
        id: '2',
        name: 'Stanford University',
        location: 'Stanford, California',
        website: 'https://www.stanford.edu',
      ),
      University(
        id: '3',
        name: 'Massachusetts Institute of Technology',
        location: 'Cambridge, Massachusetts',
        website: 'https://www.mit.edu',
      ),
      University(
        id: '4',
        name: 'Yale University',
        location: 'New Haven, Connecticut',
        website: 'https://www.yale.edu',
      ),
      University(
        id: '5',
        name: 'Princeton University',
        location: 'Princeton, New Jersey',
        website: 'https://www.princeton.edu',
      ),
      University(
        id: '6',
        name: 'Columbia University',
        location: 'New York, New York',
        website: 'https://www.columbia.edu',
      ),
      University(
        id: '7',
        name: 'University of Pennsylvania',
        location: 'Philadelphia, Pennsylvania',
        website: 'https://www.upenn.edu',
      ),
      University(
        id: '8',
        name: 'Duke University',
        location: 'Durham, North Carolina',
        website: 'https://www.duke.edu',
      ),
    ];

    for (final university in sampleUniversities) {
      await _universityBox.put(university.id, university);
    }

    // Add sample criteria for each university
    final criteriaTemplates = [
      {'name': 'Academic GPA', 'value': 'High school transcript required', 'weight': 1.0, 'isRequired': true},
      {'name': 'SAT/ACT Scores', 'value': 'Standardized test scores', 'weight': 0.8, 'isRequired': false},
      {'name': 'Personal Essay', 'value': 'Personal statement and supplements', 'weight': 0.9, 'isRequired': true},
      {'name': 'Recommendations', 'value': 'Teacher and counselor letters', 'weight': 0.7, 'isRequired': true},
      {'name': 'Extracurricular Activities', 'value': 'Leadership and involvement', 'weight': 0.8, 'isRequired': true},
      {'name': 'Interview', 'value': 'Alumni or admissions interview', 'weight': 0.5, 'isRequired': false},
    ];

    int criteriaId = 1;
    for (final university in sampleUniversities) {
      for (final template in criteriaTemplates) {
        final criteria = AdmissionCriteria(
          id: criteriaId.toString(),
          universityId: university.id,
          name: template['name'] as String,
          value: template['value'] as String,
          weight: template['weight'] as double,
          isRequired: template['isRequired'] as bool,
        );
        await _criteriaBox.put(criteria.id, criteria);
        criteriaId++;
      }
    }
  }
}
