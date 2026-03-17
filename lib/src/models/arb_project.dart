import 'package:arb_toolkit/src/models/arb_entry.dart';

class ArbProject {
  final String folderPath;
  final List<String> locales;
  final List<ArbEntry> entries;
  final bool hasUnsavedChanges;

  ArbProject({
    required this.folderPath,
    required this.entries,
    required this.locales,
    this.hasUnsavedChanges = false,
});

  List<String> get keys => entries.map((e) => e.key).toList();

  int get missingCount => entries.where((e) => e.hasMissing).length;

  int get totalCells => locales.length * entries.length;

  int get filledCells => entries.fold(0, (sum, e) {
    return sum + locales.where((l) => e.values[l] != null && e.values[l]!.trim().isNotEmpty).length;
  });

  double get completionPercent => totalCells == 0 ? 0 : filledCells / totalCells;

  ArbProject copyWith({
    String? folderPath,
    List<String>? locales,
    List<ArbEntry>? entries,
    bool? hasUnsavedChanges,
}) {
    return ArbProject(
        folderPath: folderPath ?? this.folderPath,
        entries: entries ?? this.entries,
        locales: locales ?? this.locales,
        hasUnsavedChanges: hasUnsavedChanges ?? this.hasUnsavedChanges,
    );
  }
}