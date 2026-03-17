import 'dart:convert';

import 'package:http/http.dart' as http;

abstract class TranslationService {
  Future<String> translate(String text, String fromLocale, String toLocalce);
  Future<Map<String, String>> translateBatch(
      String text,
      String fromLocale,
      List<String> toLocale,
      );
}

class MyMemoryTranslationService implements TranslationService {
  static const _baseUrl = 'https://api.mymemory.translated.net/get';

  @override
  Future<String> translate(String text, String fromLocale, String toLocale) async {
    if(text.trim().isEmpty) return '';

    final normalizedForm = _normalizeLangCode(fromLocale);
    final normalizedTo = _normalizeLangCode(toLocale);

    final uri = Uri.parse('$_baseUrl?q=${Uri.encodeComponent(text)}'
        '&langpair=$normalizedForm|$normalizedTo',
    );

    final response = await http.get(uri);

    if(response.statusCode != 200) {
      throw Exception('MyMemory API Error: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final responseData = data['responseData'] as Map<String, dynamic>;
    final translated = responseData['translatedText'] as String?;

    if(translated == null || translated.isEmpty) {
      throw Exception('Empty trnaslation returned');
    }

    return translated;
  }

  @override
  Future<Map<String, String>> translateBatch(
      String text,
      String fromLocale,
      List<String> toLocales,
      ) async {
    final results = <String, String>{};
    for (final locale in toLocales) {
      try {
        results[locale] = await translate(text, fromLocale, locale);
        // Small delay to respect MyMemory rate limits (free tier)
        await Future.delayed(const Duration(milliseconds: 300));
      } catch (e) {
        results[locale] = '';
      }
    }
    return results;
  }

  String _normalizeLangCode(String locale) => locale.replaceAll('_', '-').split('-').first.toLowerCase();
}