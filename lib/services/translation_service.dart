import 'dart:convert';
import 'dart:io';

class TranslationResult {
  final String text;
  final String detectedSourceCode;

  const TranslationResult({
    required this.text,
    required this.detectedSourceCode,
  });
}

/// Unrestricted live translator supporting Auto-Detect for any language and
/// any text length (chunks long text automatically).
/// Uses the public translate endpoint first, with MyMemory fallback.
class TranslationService {
  TranslationService._();

  static const Map<String, ({String code, String name})> targetLanguages = {
    'japan': (code: 'ja', name: 'Japanese'),
    'italy': (code: 'it', name: 'Italian'),
    'turkiye': (code: 'tr', name: 'Turkish'),
    'korea': (code: 'ko', name: 'Korean'),
    'china': (code: 'zh-CN', name: 'Chinese'),
    'france': (code: 'fr', name: 'French'),
    'morocco': (code: 'ar', name: 'Arabic'),
    'spain': (code: 'es', name: 'Spanish'),
    'brazil': (code: 'pt', name: 'Portuguese'),
    'pakistan': (code: 'ur', name: 'Urdu'),
    'thailand': (code: 'th', name: 'Thai'),
    'india': (code: 'hi', name: 'Hindi'),
    'indonesia': (code: 'id', name: 'Indonesian'),
    'vietnam': (code: 'vi', name: 'Vietnamese'),
    'egypt': (code: 'ar', name: 'Arabic'),
    'south_africa': (code: 'en', name: 'English'),
    'uae': (code: 'ar', name: 'Arabic'),
    'greece': (code: 'el', name: 'Greek'),
    'uk': (code: 'en', name: 'English'),
    'germany': (code: 'de', name: 'German'),
    'switzerland': (code: 'de', name: 'German'),
    'portugal': (code: 'pt', name: 'Portuguese'),
    'mexico': (code: 'es', name: 'Spanish'),
    'peru': (code: 'es', name: 'Spanish'),
    'australia': (code: 'en', name: 'English'),
  };

  static const List<({String code, String label, String ttsLocale})> allLanguages = [
    (code: 'auto', label: '✨ Auto Detect', ttsLocale: 'en-US'),
    (code: 'en', label: 'English', ttsLocale: 'en-US'),
    (code: 'ur', label: 'Urdu (اردو)', ttsLocale: 'ur-PK'),
    (code: 'pa', label: 'Punjabi', ttsLocale: 'pa-IN'),
    (code: 'hi', label: 'Hindi (हिन्दी)', ttsLocale: 'hi-IN'),
    (code: 'ar', label: 'Arabic (العربية)', ttsLocale: 'ar-SA'),
    (code: 'fa', label: 'Persian (فارسی)', ttsLocale: 'fa-IR'),
    (code: 'tr', label: 'Turkish', ttsLocale: 'tr-TR'),
    (code: 'ja', label: 'Japanese', ttsLocale: 'ja-JP'),
    (code: 'ko', label: 'Korean', ttsLocale: 'ko-KR'),
    (code: 'zh-CN', label: 'Chinese', ttsLocale: 'zh-CN'),
    (code: 'fr', label: 'French', ttsLocale: 'fr-FR'),
    (code: 'es', label: 'Spanish', ttsLocale: 'es-ES'),
    (code: 'it', label: 'Italian', ttsLocale: 'it-IT'),
    (code: 'de', label: 'German', ttsLocale: 'de-DE'),
    (code: 'pt', label: 'Portuguese', ttsLocale: 'pt-BR'),
    (code: 'th', label: 'Thai', ttsLocale: 'th-TH'),
    (code: 'id', label: 'Indonesian', ttsLocale: 'id-ID'),
    (code: 'vi', label: 'Vietnamese', ttsLocale: 'vi-VN'),
    (code: 'el', label: 'Greek', ttsLocale: 'el-GR'),
    (code: 'ru', label: 'Russian', ttsLocale: 'ru-RU'),
  ];

  static ({String code, String name}) targetForCountry(String countryId) {
    return targetLanguages[countryId] ?? (code: 'en', name: 'English');
  }

  static String labelForCode(String code) {
    for (final lang in allLanguages) {
      if (lang.code.toLowerCase() == code.toLowerCase()) {
        return lang.label.replaceAll('✨ ', '');
      }
    }
    return code.toUpperCase();
  }

  static String ttsLocaleForCode(String code, {String fallback = 'en-US'}) {
    for (final lang in allLanguages) {
      if (lang.code.toLowerCase() == code.toLowerCase()) {
        return lang.ttsLocale;
      }
    }
    return fallback;
  }

  /// Translates ANY text (no length or language restriction) into [targetCode].
  static Future<TranslationResult> translate({
    required String text,
    String sourceCode = 'auto',
    required String targetCode,
  }) async {
    final clean = text.trim();
    if (clean.isEmpty) {
      return TranslationResult(text: '', detectedSourceCode: sourceCode);
    }

    if (sourceCode != 'auto' &&
        sourceCode.split('-').first.toLowerCase() ==
            targetCode.split('-').first.toLowerCase()) {
      return TranslationResult(text: clean, detectedSourceCode: sourceCode);
    }

    final chunks = _splitIntoChunks(clean, maxLen: 900);
    final out = <String>[];
    String detected = sourceCode;

    for (final chunk in chunks) {
      final res = await _translateChunk(
        chunk: chunk,
        sourceCode: sourceCode,
        targetCode: targetCode,
      );
      out.add(res.text);
      if (detected == 'auto' && res.detectedSourceCode.isNotEmpty) {
        detected = res.detectedSourceCode;
      }
    }

    return TranslationResult(
      text: out.join(' '),
      detectedSourceCode: detected,
    );
  }

  static Future<TranslationResult> _translateChunk({
    required String chunk,
    required String sourceCode,
    required String targetCode,
  }) async {
    // Primary: Google Translate free gtx endpoint (supports auto-detect & all languages)
    try {
      return await _translateWithGtx(chunk, sourceCode, targetCode);
    } catch (_) {
      // Fallback: MyMemory API
      final fallbackSrc = sourceCode == 'auto' ? 'en' : sourceCode;
      return await _translateWithMyMemory(chunk, fallbackSrc, targetCode);
    }
  }

  static Future<TranslationResult> _translateWithGtx(
    String text,
    String sourceCode,
    String targetCode,
  ) async {
    final uri = Uri.https('translate.googleapis.com', '/translate_a/single', {
      'client': 'gtx',
      'sl': sourceCode,
      'tl': targetCode,
      'dt': 't',
      'q': text,
    });

    final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    try {
      final req = await client.getUrl(uri);
      req.headers.set('User-Agent', 'Mozilla/5.0');
      final res = await req.close().timeout(const Duration(seconds: 12));
      final body = await res.transform(utf8.decoder).join();

      if (res.statusCode != 200) {
        throw Exception('HTTP ${res.statusCode}');
      }

      final decoded = jsonDecode(body);
      if (decoded is! List || decoded.isEmpty || decoded[0] is! List) {
        throw Exception('Unexpected response format.');
      }

      final buffer = StringBuffer();
      for (final seg in decoded[0] as List) {
        if (seg is List && seg.isNotEmpty && seg[0] != null) {
          buffer.write(seg[0].toString());
        }
      }

      final translated = buffer.toString().trim();
      if (translated.isEmpty) {
        throw Exception('Empty translation.');
      }

      final detected = (decoded.length > 2 && decoded[2] is String)
          ? decoded[2] as String
          : sourceCode;

      return TranslationResult(
        text: translated,
        detectedSourceCode: detected,
      );
    } on SocketException {
      throw Exception('Internet connection required for live translation.');
    } finally {
      client.close();
    }
  }

  static Future<TranslationResult> _translateWithMyMemory(
    String text,
    String sourceCode,
    String targetCode,
  ) async {
    final uri = Uri.https('api.mymemory.translated.net', '/get', {
      'q': text,
      'langpair': '$sourceCode|$targetCode',
    });

    final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    try {
      final request = await client.getUrl(uri);
      final response = await request.close().timeout(const Duration(seconds: 12));
      final body = await response.transform(utf8.decoder).join();

      if (response.statusCode != 200) {
        throw Exception('Translation service unavailable (${response.statusCode}).');
      }

      final jsonMap = jsonDecode(body) as Map<String, dynamic>;
      final data = jsonMap['responseData'] as Map<String, dynamic>?;
      final translated = data?['translatedText']?.toString().trim() ?? '';

      if (translated.isEmpty) {
        throw Exception('Could not translate this text right now.');
      }

      return TranslationResult(
        text: _unescapeHtml(translated),
        detectedSourceCode: sourceCode,
      );
    } on SocketException {
      throw Exception('Internet connection required for live translation.');
    } finally {
      client.close();
    }
  }

  static List<String> _splitIntoChunks(String text, {required int maxLen}) {
    if (text.length <= maxLen) return [text];
    final chunks = <String>[];
    final words = text.split(RegExp(r'\s+'));
    var current = StringBuffer();

    for (final w in words) {
      if (current.length + w.length + 1 > maxLen && current.isNotEmpty) {
        chunks.add(current.toString());
        current = StringBuffer();
      }
      if (current.isNotEmpty) current.write(' ');
      current.write(w);
    }
    if (current.isNotEmpty) chunks.add(current.toString());
    return chunks;
  }

  static String _unescapeHtml(String input) {
    return input
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&apos;', "'")
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>');
  }
}
