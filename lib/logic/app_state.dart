import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'image_processor.dart';

class AppState extends ChangeNotifier {
  Uint8List? displayBytes;
  img.Image? decodedImage;
  Uint8List? originalBytes;
  bool isLoading = false;
  String status = "Ready";
  final ImagePicker _picker = ImagePicker();

  // 1. Pick and Decode Image
  Future<void> pickImage() async {
    final file = await _picker.pickImage(source: ImageSource.gallery);
    if (file == null) return;

    isLoading = true;
    status = "Decoding...";
    notifyListeners();

    try {
      final bytes = await file.readAsBytes();
      // Decode image in background to avoid UI freeze
      final decoded = await compute(img.decodeImage, bytes);

      if (decoded != null) {
        displayBytes = bytes;
        originalBytes = bytes;
        decodedImage = decoded;
        status = "Loaded: ${decoded.width}x${decoded.height}";
      } else {
        status = "Failed to decode image";
      }
    } catch (e) {
      status = "Error: $e";
    }

    isLoading = false;
    notifyListeners();
  }

  // 2. Apply Filter / Transformation
  Future<void> apply(String filter, [Map<String, dynamic>? params]) async {
    if (decodedImage == null) return;

    // Handle Reset immediately
    if (filter == 'Reset') {
      displayBytes = originalBytes;
      status = "Reset";
      notifyListeners();
      return;
    }

    // Handle Stats separately (returns String info, not image bytes)
    if (filter == 'Stats') {
      try {
        String s = await compute(runStatsIso, decodedImage!);
        status = s;
      } catch (e) {
        status = "Stats Error: $e";
      }
      notifyListeners();
      return;
    }

    // Handle all other C++ Filters
    isLoading = true;
    status = "Processing $filter...";
    notifyListeners();

    try {
      // Send to Isolate (Background Thread)
      final res = await compute(runIso, ProcessReq(filter, decodedImage!, params ?? {}));
      displayBytes = res;
      status = "Done: $filter";
    } catch (e) {
      status = "Error: $e";
    }

    isLoading = false;
    notifyListeners();
  }
}