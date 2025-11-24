import 'dart:ffi';
import 'dart:io';

typedef C_Void = Void Function(Pointer<Uint8>, Int32, Int32);
typedef Dart_Void = void Function(Pointer<Uint8>, int, int);

typedef C_Flip = Void Function(Pointer<Uint8>, Int32, Int32, Int32);
typedef Dart_Flip = void Function(Pointer<Uint8>, int, int, int);

typedef C_Param = Void Function(Pointer<Uint8>, Int32, Int32, Int32, Int32);
typedef Dart_Param = void Function(Pointer<Uint8>, int, int, int, int);

typedef C_Float = Void Function(Pointer<Uint8>, Int32, Int32, Float);
typedef Dart_Float = void Function(Pointer<Uint8>, int, int, double);

typedef C_Int = Void Function(Pointer<Uint8>, Int32, Int32, Int32);
typedef Dart_Int = void Function(Pointer<Uint8>, int, int, int);

typedef C_Stats = Int32 Function(Pointer<Uint8>, Int32, Int32);
typedef Dart_Stats = int Function(Pointer<Uint8>, int, int);

class NativeBridge {
  late DynamicLibrary _lib;
  NativeBridge() {
    if (Platform.isWindows) {
      _lib = DynamicLibrary.open('image_toolbox_cpp.dll');
    } else { throw UnsupportedError('Windows only'); }
  }

  // Existing
  void grayscale(Pointer<Uint8> p, int w, int h) => _lib.lookupFunction<C_Void, Dart_Void>('apply_grayscale')(p, w, h);
  void flip(Pointer<Uint8> p, int w, int h, int m) => _lib.lookupFunction<C_Flip, Dart_Flip>('flip_image')(p, w, h, m);
  void translate(Pointer<Uint8> p, int w, int h, int x, int y) => _lib.lookupFunction<C_Param, Dart_Param>('translate_image')(p, w, h, x, y);
  void zoom(Pointer<Uint8> p, int w, int h, double f) => _lib.lookupFunction<C_Float, Dart_Float>('zoom_center')(p, w, h, f);
  void rotate(Pointer<Uint8> p, int w, int h, int a) => _lib.lookupFunction<C_Int, Dart_Int>('rotate_image')(p, w, h, a);
  void skew(Pointer<Uint8> p, int w, int h, double v) => _lib.lookupFunction<C_Float, Dart_Float>('skew_image')(p, w, h, v);

  // --- TRANSFORMATIONS ---
  void negative(Pointer<Uint8> p, int w, int h) => _lib.lookupFunction<C_Void, Dart_Void>('apply_negative')(p, w, h);
  void log(Pointer<Uint8> p, int w, int h) => _lib.lookupFunction<C_Void, Dart_Void>('apply_log')(p, w, h);
  void gamma(Pointer<Uint8> p, int w, int h, double g) => _lib.lookupFunction<C_Float, Dart_Float>('apply_gamma')(p, w, h, g);
  void bitPlane(Pointer<Uint8> p, int w, int h, int bit) => _lib.lookupFunction<C_Int, Dart_Int>('bit_plane_slicing')(p, w, h, bit);
  void graySlice(Pointer<Uint8> p, int w, int h, int min, int max) => _lib.lookupFunction<C_Param, Dart_Param>('gray_level_slicing')(p, w, h, min, max);

  // --- NEW SMOOTHING FILTERS ---
  void traditional(Pointer<Uint8> p, int w, int h) => _lib.lookupFunction<C_Void, Dart_Void>('apply_traditional')(p, w, h);
  void pyramidal(Pointer<Uint8> p, int w, int h) => _lib.lookupFunction<C_Void, Dart_Void>('apply_pyramidal')(p, w, h);
  void circular(Pointer<Uint8> p, int w, int h) => _lib.lookupFunction<C_Void, Dart_Void>('apply_circular')(p, w, h);
  void cone(Pointer<Uint8> p, int w, int h) => _lib.lookupFunction<C_Void, Dart_Void>('apply_cone')(p, w, h);

  List<int> stats(Pointer<Uint8> p, int w, int h) {
    int res = _lib.lookupFunction<C_Stats, Dart_Stats>('get_stats')(p, w, h);
    return [(res >> 16) & 0xFF, res & 0xFF];
  }
}