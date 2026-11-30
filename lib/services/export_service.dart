
import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'database_service.dart';

class ExportService {
  static Future<void> exportSunsets() async {
    final sunsets = await DatabaseService.instance.getSunsets();

    final data = {
      'application': 'Sunset Diary 2.0',
      'exportedAt': DateTime.now().toIso8601String(),
      'total': sunsets.length,
      'sunsets': sunsets.map((sunset) {
        return {
          'id': sunset.id,
          'title': sunset.title,
          'place': sunset.place,
          'description': sunset.description,
          'date': sunset.date,
          'latitude': sunset.latitude,
          'longitude': sunset.longitude,
          'favorite': sunset.favorite,
          'rating': sunset.rating,
        };
      }).toList(),
    };

    final json = const JsonEncoder.withIndent('  ').convert(data);

    final directory = await getTemporaryDirectory();
    final file = File(p.join(directory.path, 'sunset_diary_export.json'));

    await file.writeAsString(json, flush: true);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/json')],
        subject: 'Exportación de Sunset Diary',
      ),
    );
  }
}
