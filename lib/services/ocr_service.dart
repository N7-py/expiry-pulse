import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class OcrService {
  final _textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);

  /// Extracts the most likely expiry date from an image file.
  /// Returns null if no date is found.
  Future<OcrResult?> extractFromImage(File imageFile) async {
    final inputImage = InputImage.fromFile(imageFile);
    final recognizedText = await _textRecognizer.processImage(inputImage);
    final fullText = recognizedText.text;

    final date = _extractDate(fullText);
    final price = _extractPrice(fullText);
    final name = _extractItemName(fullText);

    if (date == null) return null;

    return OcrResult(
      rawText: fullText,
      detectedDate: date,
      detectedPrice: price,
      suggestedName: name,
    );
  }

  DateTime? _extractDate(String text) {
    // Patterns to match: MM/YY, MM/YYYY, MM-YY, MM-YYYY, Month YYYY,
    // EXP: MM/YY, BEST BY: Month DD YYYY, etc.
    final patterns = [
      // EXP 12/26 or EXP: 12/2026 or EXPIRY 12/26
      RegExp(
        r'(?:exp(?:iry|ires?|\.)?|best\s*by|use\s*by|bb|sell\s*by)[:\s]+(\d{1,2})[\/\-](\d{2,4})',
        caseSensitive: false,
      ),
      // MM/DD/YYYY or MM/YYYY standalone
      RegExp(r'\b(\d{1,2})[\/\-](\d{2,4})\b'),
      // "January 2027" or "Jan 27"
      RegExp(
        r'\b(jan(?:uary)?|feb(?:ruary)?|mar(?:ch)?|apr(?:il)?|may|jun(?:e)?|jul(?:y)?|aug(?:ust)?|sep(?:tember)?|oct(?:ober)?|nov(?:ember)?|dec(?:ember)?)\s+(\d{2,4})\b',
        caseSensitive: false,
      ),
    ];

    for (final pattern in patterns) {
      final match = pattern.firstMatch(text);
      if (match != null) {
        final parsed = _parseMatch(match, pattern);
        if (parsed != null) return parsed;
      }
    }
    return null;
  }

  DateTime? _parseMatch(RegExpMatch match, RegExp pattern) {
    try {
      final g1 = match.group(1) ?? '';
      final g2 = match.group(2) ?? '';

      // Month-name pattern
      if (RegExp(r'[a-zA-Z]').hasMatch(g1)) {
        final month = _monthNameToNumber(g1);
        if (month == null) return null;
        int year = int.parse(g2);
        if (year < 100) year += 2000;
        return DateTime(year, month, 1);
      }

      // Numeric MM/YY or MM/YYYY
      int month = int.parse(g1);
      int year = int.parse(g2);
      if (year < 100) year += 2000;
      if (month < 1 || month > 12) return null;
      return DateTime(year, month, 1);
    } catch (_) {
      return null;
    }
  }

  int? _monthNameToNumber(String name) {
    const months = {
      'jan': 1, 'feb': 2, 'mar': 3, 'apr': 4, 'may': 5, 'jun': 6,
      'jul': 7, 'aug': 8, 'sep': 9, 'oct': 10, 'nov': 11, 'dec': 12,
    };
    return months[name.toLowerCase().substring(0, 3)];
  }

  double? _extractPrice(String text) {
    final pricePattern = RegExp(r'\$\s?(\d+\.?\d{0,2})');
    final match = pricePattern.firstMatch(text);
    if (match != null) {
      return double.tryParse(match.group(1) ?? '');
    }
    return null;
  }

  String? _extractItemName(String text) {
    // Grab the first meaningful line that isn't a date/price keyword
    final lines = text
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.length > 2)
        .where((l) => !RegExp(
              r'^(exp|best|use|sell|bb|www\.|https?)',
              caseSensitive: false,
            ).hasMatch(l))
        .toList();

    return lines.isNotEmpty ? lines.first : null;
  }

  Future<void> dispose() async {
    await _textRecognizer.close();
  }
}

class OcrResult {
  final String rawText;
  final DateTime detectedDate;
  final double? detectedPrice;
  final String? suggestedName;

  OcrResult({
    required this.rawText,
    required this.detectedDate,
    this.detectedPrice,
    this.suggestedName,
  });
}
