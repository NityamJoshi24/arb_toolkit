# arb_toolkit

A Dart library for parsing, editing, and writing Flutter ARB localization files.

## Features

- Parse a folder of `.arb` files into a unified in-memory model
- Preserve key order and `@metadata` (descriptions, placeholders)
- Detect missing translations across locales
- Write back to disk with correct JSON formatting
- Pluggable translation providers (MyMemory included, swap to DeepL/Google easily)

## Usage
```dart
import 'package:arb_toolkit/arb_toolkit.dart';

// Parse
final project = ArbParser.parseFolder('./lib/l10n');

// Inspect
print(project.locales);           // [en, hi, gu]
print(project.missingCount);      // 3
print(project.completionPercent); // 0.85

// Edit
final notifier = ...; // use with Riverpod or plain Dart

// Auto-translate
final service = MyMemoryTranslationService();
final result = await service.translate('Hello', 'en', 'hi');
print(result); // नमस्ते

// Save
ArbWriter.writeProject(project);
```

## Supported file naming

| Filename | Detected locale |
|---|---|
| `app_en.arb` | `en` |
| `app_hi.arb` | `hi` |
| `app_zh_TW.arb` | `zh_TW` |

## Translation providers

| Provider | Free | Requires key |
|---|---|---|
| `MyMemoryTranslationService` | ✓ | No |
| Custom (implement `TranslationService`) | — | — |