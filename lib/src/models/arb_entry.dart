class ArbEntry {
  final String key;
  final String? description;
  final List<String> placeholders;
  final Map<String, String?> values;
  bool reviewed;

  ArbEntry({
    required this.key,
    this.description,
    this.placeholders = const [],
    required this.values,
    this.reviewed = false,
});

  bool get hasMissing => values.values.any((v) => v == null || v.trim().isEmpty);

  List<String> missingLocales(List<String> allLocales) => allLocales.where((l) => values[l] == null || values[l]!.trim().isEmpty).toList();

  ArbEntry copyWith({
    String? key,
    String? description,
    List<String>? placeholders,
    Map<String, String?>? values,
    bool? reviewed,
}) {
    return ArbEntry(
        key: key ?? this.key,
        values: values ?? Map.from(this.values),
        description: description ?? this.description,
        placeholders: placeholders ?? this.placeholders,
        reviewed: reviewed ?? this.reviewed,
    );
  }
}