import 'package:file_picker/file_picker.dart';

/// Makes the app think that the user selects the file of [path], or that they
/// cancel it if it is `null`.
void selectFile(String? path) => FilePicker.platform = _FakeFilePicker(path);

class _FakeFilePicker extends FilePicker {
  _FakeFilePicker(this.path);

  final String? path;

  @override
  Future<FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    dynamic Function(FilePickerStatus)? onFileLoading,
    bool? allowCompression = false,
    int compressionQuality = 0,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async => path == null
      ? null
      : FilePickerResult([PlatformFile(name: 'file', size: 0, path: path)]);
}
