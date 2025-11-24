import 'dart:ffi';
import 'dart:typed_data';
import 'package:ffi/ffi.dart';
import 'package:image/image.dart' as img;
import '../core/native_bridge.dart';

class ProcessReq {
  final String filter;
  final img.Image image;
  final Map<String, dynamic> params;
  ProcessReq(this.filter, this.image, this.params);
}

Uint8List runIso(ProcessReq req) {
  final bridge = NativeBridge();

  // 1. Create a working copy
  img.Image working = img.Image.from(req.image);

  // 2. Ensure 4 channels (RGBA)
  if (working.numChannels != 4) {
    final rgbaImage = img.Image(
      width: working.width,
      height: working.height,
      numChannels: 4,
    );
    img.compositeImage(rgbaImage, working);
    working = rgbaImage;
  }

  // 3. Get bytes
  Uint8List bytes = working.toUint8List();
  int size = bytes.length;

  // 4. Allocate C++ Memory
  Pointer<Uint8> ptr = malloc.allocate<Uint8>(size);

  try {
    // 5. Fast Copy
    ptr.asTypedList(size).setAll(0, bytes);

    // 6. Call C++ Functions
    switch (req.filter) {
    // Geometry
      case 'Translate': bridge.translate(ptr, working.width, working.height, req.params['x']??0, req.params['y']??0); break;
      case 'Rotate': bridge.rotate(ptr, working.width, working.height, req.params['a']??0); break;
      case 'Zoom': bridge.zoom(ptr, working.width, working.height, req.params['f']??1.0); break;
      case 'Skew': bridge.skew(ptr, working.width, working.height, req.params['s']??0.0); break;
      case 'Flip H': bridge.flip(ptr, working.width, working.height, 1); break;
      case 'Flip V': bridge.flip(ptr, working.width, working.height, 0); break;
      case 'Flip Both': bridge.flip(ptr, working.width, working.height, 2); break;

    // Transformations
      case 'Grayscale': bridge.grayscale(ptr, working.width, working.height); break;
      case 'Negative':  bridge.negative(ptr, working.width, working.height); break;
      case 'Log':       bridge.log(ptr, working.width, working.height); break;
      case 'Gamma':     bridge.gamma(ptr, working.width, working.height, req.params['g']?.toDouble() ?? 1.0); break;
      case 'Bit Plane': bridge.bitPlane(ptr, working.width, working.height, req.params['bit']?.toInt() ?? 6); break;
      case 'Gray Slice': bridge.graySlice(ptr, working.width, working.height, req.params['min']?.toInt() ?? 130, req.params['max']?.toInt() ?? 200); break;

    // Smoothing
      case 'Traditional': bridge.traditional(ptr, working.width, working.height); break;
      case 'Pyramidal':   bridge.pyramidal(ptr, working.width, working.height); break;
      case 'Circular':    bridge.circular(ptr, working.width, working.height); break;
      case 'Cone':        bridge.cone(ptr, working.width, working.height); break;
    }

    // 7. Retrieve Data
    Uint8List raw = ptr.asTypedList(size);

    // Reconstruct image
    img.Image result = img.Image.fromBytes(
        width: working.width,
        height: working.height,
        bytes: raw.buffer,
        order: img.ChannelOrder.rgba,
        numChannels: 4
    );

    // ⚡ SPEED BOOST: Use BMP (Instant) instead of PNG (Slow)
    return Uint8List.fromList(img.encodeBmp(result));

  } finally {
    malloc.free(ptr);
  }
}

String runStatsIso(img.Image src) {
  final bridge = NativeBridge();
  img.Image working = src;
  if (working.numChannels != 4) {
    final rgbaImage = img.Image(width: working.width, height: working.height, numChannels: 4);
    img.compositeImage(rgbaImage, working);
    working = rgbaImage;
  }
  Uint8List bytes = working.toUint8List();
  int size = bytes.length;
  Pointer<Uint8> ptr = malloc.allocate<Uint8>(size);
  try {
    ptr.asTypedList(size).setAll(0, bytes);
    List<int> s = bridge.stats(ptr, working.width, working.height);
    return "Min: ${s[0]} | Max: ${s[1]}";
  } finally {
    malloc.free(ptr);
  }
}