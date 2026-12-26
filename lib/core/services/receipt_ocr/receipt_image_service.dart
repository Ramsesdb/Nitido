import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:nitido/core/utils/image_compression.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class ReceiptImageService {
  ReceiptImageService({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  Future<File?> pickAndCompress({required ImageSource source}) async {
    final picked = await _picker.pickImage(
      source: source,
      // The system does it faster, and it reads formats that `image` does not
      maxWidth: kMaxImageSide.toDouble(),
      maxHeight: kMaxImageSide.toDouble(),
      imageQuality: 82,
    );
    if (picked == null) return null;

    return compressToTemp(File(picked.path));
  }

  Future<File> compressToTemp(File sourceFile) async {
    final encoded = await compressImage(await sourceFile.readAsBytes());
    if (encoded == null) {
      throw const FormatException('error.image_corrupt');
    }

    final tmpDir = await getTemporaryDirectory();
    final ocrDir = Directory(p.join(tmpDir.path, 'receipt_ocr'));
    await ocrDir.create(recursive: true);

    final outPath = p.join(
      ocrDir.path,
      'receipt_${DateTime.now().microsecondsSinceEpoch}.jpg',
    );
    final outFile = File(outPath);
    await outFile.writeAsBytes(encoded, flush: true);
    return outFile;
  }
}
