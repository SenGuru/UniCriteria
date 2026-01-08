import 'package:fuzzy/fuzzy.dart';
import '../models/university.dart';
import 'storage_service.dart';

class SearchService {
  final StorageService _storageService = StorageService();

  /// Search universities with fuzzy matching
  /// Returns a list of universities sorted by relevance
  List<University> search(String query) {
    if (query.isEmpty) {
      return _storageService.getAllUniversities();
    }

    final universities = _storageService.getAllUniversities();

    // Create a fuzzy search instance with university names
    final fuse = Fuzzy<University>(
      universities,
      options: FuzzyOptions(
        keys: [
          WeightedKey(
            name: 'name',
            getter: (uni) => uni.name,
            weight: 1.0,
          ),
          WeightedKey(
            name: 'location',
            getter: (uni) => uni.location,
            weight: 0.5,
          ),
        ],
        threshold: 0.4,
        distance: 100,
        findAllMatches: true,
        isCaseSensitive: false,
      ),
    );

    final results = fuse.search(query);

    return results.map((result) => result.item).toList();
  }

  /// Get search suggestions for autocomplete
  List<String> getSuggestions(String query) {
    if (query.isEmpty) {
      return [];
    }

    final universities = _storageService.getAllUniversities();

    final fuse = Fuzzy<String>(
      universities.map((u) => u.name).toList(),
      options: FuzzyOptions(
        threshold: 0.4,
        distance: 100,
        findAllMatches: true,
        isCaseSensitive: false,
      ),
    );

    final results = fuse.search(query);

    return results.take(5).map((result) => result.item).toList();
  }
}
