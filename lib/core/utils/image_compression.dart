import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

const int kMaxImageSide = 1600;

/// Returns [bytes] as a JPEG whose longest side is [kMaxImageSide] at most, or
/// null if they are not an image that can be decoded. A JPEG that already fits
/// is returned untouched, unless its pixels are rotated: not everyone who reads
/// it looks at its EXIF data. An image is never enlarged.
///
/// It runs in another isolate: decoding the photo of a camera takes seconds.
Future<Uint8List?> compressImage(Uint8List bytes) =>
    Isolate.run(() => _compress(bytes));

Uint8List? _compress(Uint8List bytes) {
  final isJpeg = bytes.length > 1 && bytes[0] == 0xFF && bytes[1] == 0xD8;

  final img.Image? decoded;
  final int? orientation;
  try {
    // It is already returned upright
    decoded = img.decodeImage(bytes);
    orientation = isJpeg
        ? img.decodeJpgExif(bytes)?.imageIfd.orientation
        : null;
  } catch (_) {
    // Some decoders throw with truncated files
    return null;
  }
  if (decoded == null) return null;

  final fits =
      decoded.width <= kMaxImageSide && decoded.height <= kMaxImageSide;
  final isUpright = orientation == null || orientation == 1;

  if (fits && isJpeg && isUpright) return bytes;

  var result = fits
      ? decoded
      : img.copyResize(
          decoded,
          width: decoded.width >= decoded.height ? kMaxImageSide : null,
          height: decoded.height > decoded.width ? kMaxImageSide : null,
          interpolation: img.Interpolation.cubic,
        );

  if (result.hasAlpha) {
    // JPEG has no transparency: without a background, it would become black
    final paper = img.Image(width: result.width, height: result.height)
      ..clear(img.ColorRgb8(255, 255, 255));
    result = img.compositeImage(paper, result.convert(numChannels: 4));
  }

  return img.encodeJpg(result, quality: 82);
}
