import 'dart:io';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:image_picker/image_picker.dart';

class OCRService {
  static final OCRService _instance = OCRService._internal();
  factory OCRService() => _instance;
  OCRService._internal();

  final textRecognizer = GoogleMlKit.vision.textRecognizer();
  final ImagePicker _picker = ImagePicker();

  Future<File?> pickImage({bool fromCamera = true}) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: fromCamera ? ImageSource.camera : ImageSource.gallery,
        imageQuality: 80,
      );

      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      print('Error picking image: $e');
      return null;
    }
  }

  Future<String?> extractTextFromImage(File imageFile) async {
    try {
      final inputImage = InputImage.fromFile(imageFile);
      final RecognizedText recognizedText = await textRecognizer.processImage(
        inputImage,
      );

      String extractedText = '';
      for (TextBlock block in recognizedText.blocks) {
        for (TextLine line in block.lines) {
          extractedText += '${line.text}\n';
        }
      }

      return extractedText.trim();
    } catch (e) {
      print('Error extracting text: $e');
      return null;
    }
  }

  double? extractMeterReading(String text) {
    try {
      // Remove all non-numeric characters except decimal points
      String cleanedText = text.replaceAll(RegExp(r'[^\d.]'), '');

      // Look for patterns that might be meter readings
      // Common patterns: numbers with 4-8 digits, possibly with decimals
      RegExp meterPattern = RegExp(r'\d{4,8}(?:\.\d+)?');
      Iterable<RegExpMatch> matches = meterPattern.allMatches(cleanedText);

      if (matches.isNotEmpty) {
        // Get the largest number as it's likely the meter reading
        double maxReading = 0;
        for (RegExpMatch match in matches) {
          double reading = double.tryParse(match.group(0) ?? '') ?? 0;
          if (reading > maxReading && reading < 999999) {
            // Reasonable meter reading range
            maxReading = reading;
          }
        }

        return maxReading > 0 ? maxReading : null;
      }

      return null;
    } catch (e) {
      print('Error parsing meter reading: $e');
      return null;
    }
  }

  Future<double?> processMeterImage(File imageFile) async {
    try {
      String? extractedText = await extractTextFromImage(imageFile);
      if (extractedText != null && extractedText.isNotEmpty) {
        return extractMeterReading(extractedText);
      }
      return null;
    } catch (e) {
      print('Error processing meter image: $e');
      return null;
    }
  }

  void dispose() {
    textRecognizer.close();
  }
}
