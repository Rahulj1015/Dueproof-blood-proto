import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class OcrSuggestion {
  OcrSuggestion({this.name, this.phone, this.amount});

  final String? name;
  final String? phone;
  final double? amount;
}

class OcrService {
  final TextRecognizer _recognizer =
      TextRecognizer(script: TextRecognitionScript.devanagiri);

  Future<OcrSuggestion> recognize(String imagePath) async {
    final input = InputImage.fromFilePath(imagePath);
    final result = await _recognizer.processImage(input);
    final text = result.text;

    final phoneMatch =
        RegExp(r'(?:\+91[\s-]*)?[6-9]\d{9}').firstMatch(text);
    final amountMatches = RegExp(r'(?:₹|rs\.?|रु\.?\s*)\s*([0-9][0-9,]*)',
            caseSensitive: false)
        .allMatches(text);
    final numericMatches =
        RegExp(r'\b([0-9]{2,6}(?:,[0-9]{2,3})*)\b').allMatches(text);

    double? amount;
    for (final match in amountMatches) {
      amount = double.tryParse(match.group(1)!.replaceAll(',', ''));
      if (amount != null) break;
    }
    if (amount == null && numericMatches.isNotEmpty) {
      amount = double.tryParse(
        numericMatches.last.group(1)!.replaceAll(',', ''),
      );
    }

    final lines = text
        .split(RegExp(r'\n'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    String? name;
    for (final line in lines.take(8)) {
      if (RegExp(r'[0-9₹]').hasMatch(line)) continue;
      if (line.length >= 3 && line.length <= 40) {
        name = line;
        break;
      }
    }

    return OcrSuggestion(
      name: name,
      phone: phoneMatch?.group(0)?.replaceAll(RegExp(r'[\s+-]'), ''),
      amount: amount,
    );
  }

  Future<void> close() => _recognizer.close();
}
