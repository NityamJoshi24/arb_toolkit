import 'dart:convert';
import 'dart:io';
import 'package:arb_toolkit/src/models/arb_entry.dart';
import 'package:arb_toolkit/src/models/arb_project.dart';
import 'package:path/path.dart' as p;

class ArbParser {
  static ArbProject parseFolder(String folderPath) {
    final dir = Directory(folderPath);

    if(!dir.existsSync()) {
      throw Exception('Folder does not exist: $folderPath');
    }

    final arbFiles = dir.listSync().whereType<File>().where((f) => f.path.endsWith('.arb')).toList()..sort((a,b) => a.path.compareTo(b.path));

    if(arbFiles.isEmpty) {
      throw Exception('No .arb files found in $folderPath');
    }

    final Map<String, Map<String, dynamic>> rawByLocale = {};

    for(final file in arbFiles) {
      final locale = _extractLocale(file.path);
      if(locale == null) continue;

      try{
        final content = file.readAsStringSync();
        rawByLocale[locale] = jsonDecode(content) as Map<String, dynamic>;
      } catch (e) {
        throw Exception('Failed to parse ${p.basename(file.path)}: $e');
      }
    }

    if(rawByLocale.isEmpty) {
      throw Exception('No valid .arb files could be parsed');
    }

    return _buildProject(folderPath, rawByLocale);
  }

  static String? _extractLocale(String filePath) {
    final name = p.basenameWithoutExtension(filePath);
    final parts = name.split('_');
    if(parts.length<2) return null;

    if(parts.length>=3) {
      final possibleRegion = parts.last;
      if(possibleRegion.length == 2 && possibleRegion == possibleRegion.toUpperCase()) {
        return '${parts[parts.length - 2]}_$possibleRegion';
      }
    }

    return parts.last;
  }

  static ArbProject _buildProject(
      String folderPath,
      Map<String, Map<String, dynamic>> rawByLocale,
      ) {
    final locales = rawByLocale.keys.toList()..sort();

    final allKeys = <String>{};
    for(final raw in rawByLocale.values) {
      allKeys.addAll(raw.keys.where((k) => !k.startsWith('@')),
      );
    }

    final firstLocaleRaw = rawByLocale[locales.first]!;
    final orderedKeys = [
      ...firstLocaleRaw.keys.where((k) => !k.startsWith('@')),
      ...allKeys.where((k) => !firstLocaleRaw.containsKey(k)),
    ];

    final entries = <ArbEntry>[];

    for(final key in orderedKeys) {
      String? description;
      List<String> placeholders = [];

      for(final raw in rawByLocale.values) {
        final meta = raw['@$key'];
        if(meta is Map<String, dynamic>) {
          description ??= meta['description'] as String?;
          final ph = meta['placeholders'];
          if(ph is Map && placeholders.isEmpty) {
            placeholders = ph.keys.cast<String>().toList();
          }
          break;
        }
      }

      final values = <String, String?>{};
      for(final locale in locales) {
        final raw = rawByLocale[locale]!;
        final val = raw[key];
        values[locale] = (val is String && val.trim().isNotEmpty) ? val : null;
      }

      entries.add(ArbEntry(key: key, values: values, description: description, placeholders: placeholders));
    }

    return ArbProject(folderPath: folderPath, entries: entries, locales: locales);
  }
}