import 'dart:convert';
import 'dart:io';
import 'package:glucopatch/features/dashboard/data/repositories/glucose_repository.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'package:intl/intl.dart';

class BackupService {
  final GlucoseRepository _glucoseRepository;

  BackupService(this._glucoseRepository);

  Future<void> exportData() async {
    // 1. Fetch all data
    final readings = await _glucoseRepository.getAllReadings();

    // 2. Convert to JSON
    final List<Map<String, dynamic>> jsonList = readings
        .map(
          (r) => {
            'value': r.value,
            'timestamp': r.timestamp.toIso8601String(),
            'trend': r.trend.toString(),
          },
        )
        .toList();

    final jsonString = jsonEncode({
      'version': '1.0',
      'exported_at': DateTime.now().toIso8601String(),
      'readings': jsonList,
    });

    // 3. Write to temp file
    final directory = await getTemporaryDirectory();
    final dateStr = DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    final file = File('${directory.path}/glucopatch_backup_$dateStr.json');
    await file.writeAsString(jsonString);

    // 4. Share file
    await Share.shareXFiles([XFile(file.path)], text: 'GlucoPatch Data Backup');
  }

  Future<void> importData() async {
    // 1. Pick file
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );

    if (result != null) {
      final file = File(result.files.single.path!);
      final jsonString = await file.readAsString();

      // 2. Parse JSON
      final Map<String, dynamic> data = jsonDecode(jsonString);
      final List<dynamic> readings = data['readings'];

      // 3. Import to DB (Optimistic)
      // In a real app, we'd use a batch transaction
      for (var r in readings) {
        // TODO: Implement real import
        print('Importing reading: $r');
      }
    }
  }
}
