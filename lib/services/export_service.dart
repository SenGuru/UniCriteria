import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/university.dart';
import 'storage_service.dart';

class ExportService {
  final StorageService _storageService = StorageService();

  /// Export a single university to CSV format
  Future<String> exportToCSV(University university) async {
    final criteria = _storageService.getCriteriaForUniversity(university.id);

    final rows = <List<dynamic>>[
      ['University Information'],
      ['Name', university.name],
      ['Location', university.location],
      ['Website', university.website ?? 'N/A'],
      [],
      ['Admission Criteria (Ranked by Weight)'],
      ['Rank', 'Criteria', 'Value', 'Weight', 'Required'],
    ];

    int rank = 1;
    for (final c in criteria) {
      rows.add([
        rank,
        c.name,
        c.value,
        '${(c.weight * 100).toInt()}%',
        c.isRequired ? 'Yes' : 'No',
      ]);
      rank++;
    }

    final csvData = const ListToCsvConverter().convert(rows);
    final fileName = '${university.name.replaceAll(' ', '_')}_criteria.csv';
    final file = await _saveFile(fileName, csvData);

    return file.path;
  }

  /// Export multiple universities to CSV
  Future<String> exportAllToCSV(List<University> universities) async {
    final rows = <List<dynamic>>[
      [
        'Name',
        'Location',
        'Website',
        'Is Favorite',
        'Top Criteria 1',
        'Top Criteria 2',
        'Top Criteria 3',
      ],
    ];

    for (final university in universities) {
      final criteria = _storageService.getCriteriaForUniversity(university.id);
      rows.add([
        university.name,
        university.location,
        university.website ?? 'N/A',
        university.isFavorite ? 'Yes' : 'No',
        criteria.isNotEmpty ? criteria[0].name : '',
        criteria.length > 1 ? criteria[1].name : '',
        criteria.length > 2 ? criteria[2].name : '',
      ]);
    }

    final csvData = const ListToCsvConverter().convert(rows);
    final file = await _saveFile('universities_comparison.csv', csvData);

    return file.path;
  }

  /// Share a file
  Future<void> shareFile(String filePath) async {
    await Share.shareXFiles([XFile(filePath)]);
  }

  /// Helper to save file to device
  Future<File> _saveFile(
    String fileName,
    dynamic content, {
    bool isBinary = false,
  }) async {
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/$fileName');

    if (isBinary) {
      await file.writeAsBytes(content as List<int>);
    } else {
      await file.writeAsString(content as String);
    }

    return file;
  }
}
