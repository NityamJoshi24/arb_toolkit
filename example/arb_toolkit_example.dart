import 'package:arb_toolkit/arb_toolkit.dart';

void main() {
  // Parse a folder of .arb files
  final project = ArbParser.parseFolder('./example/l10n');

  print('Locales: ${project.locales}');
  print('Entries: ${project.entries.length}');
  print('Completion: ${(project.completionPercent * 100).toStringAsFixed(1)}%');

  // Update a translation
  final updated = project.entries.first.copyWith(
    values: {
      ...project.entries.first.values,
      'hi': 'नमस्ते',
    },
  );
  print('Updated: ${updated.values}');

  // Write back to disk
  ArbWriter.writeProject(project);
  print('Saved successfully.');
}