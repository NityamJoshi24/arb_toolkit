import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:arb_toolkit/src/models/arb_project.dart';
import 'package:arb_toolkit/src/models/arb_entry.dart';

class ArbWriter {
  static const _encoder = JsonEncoder.withIndent('  ');

  /// Writes all locales back to their respective .arb files
  static void writeProject(ArbProject project) {
    for (final locale in project.locales) {
      final file = _resolveFile(project.folderPath, locale);
      final content = _serialize(locale, project.entries);
      file.writeAsStringSync(content);
    }
  }

  static File _resolveFile(String folderPath, String locale) {
    final dir = Directory(folderPath);
    final existing = dir
        .listSync()
        .whereType<File>()
        .where((f) =>
    f.path.endsWith('.arb') &&
        p.basenameWithoutExtension(f.path).endsWith(locale))
        .firstOrNull;
    return existing ?? File(p.join(folderPath, 'app_$locale.arb'));
  }

  static String _serialize(String locale, List<ArbEntry> entries) {
    // Build an ordered map — insertion order is preserved in Dart
    final map = <String, dynamic>{};
    map['@@locale'] = locale;

    for (final entry in entries) {
      // Translation value
      map[entry.key] = entry.values[locale] ?? '';

      // @metadata block — only if there's something to write
      final hasMeta =
          entry.description != null || entry.placeholders.isNotEmpty;

      if (hasMeta) {
        final meta = <String, dynamic>{};

        if (entry.description != null) {
          meta['description'] = entry.description;
        }

        if (entry.placeholders.isNotEmpty) {
          meta['placeholders'] = {
            for (final ph in entry.placeholders) ph: <String, dynamic>{},
          };
        }

        map['@${entry.key}'] = meta;
      }
    }

    return _encoder.convert(map);
  }
}