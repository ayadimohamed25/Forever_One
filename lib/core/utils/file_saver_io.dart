import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Mobile/desktop: write to the documents folder, then open it with the
/// system viewer.
Future<void> saveAndOpenFile(
    Uint8List bytes, String filename, String mimeType) async {
  final dir = await getApplicationDocumentsDirectory();
  final file = File('${dir.path}/$filename');
  await file.writeAsBytes(bytes, flush: true);
  await OpenFilex.open(file.path, type: mimeType);
}

/// Open: the system PDF viewer.
Future<void> openFile(Uint8List bytes, String filename, String mimeType) =>
    saveAndOpenFile(bytes, filename, mimeType);

/// Download: the system "Save as" picker (on Android, Downloads or any
/// folder the user picks). Returns false when the user backs out.
Future<bool> downloadFile(
    Uint8List bytes, String filename, String mimeType) async {
  final ext = filename.contains('.') ? filename.split('.').last : null;
  final path = await FilePicker.platform.saveFile(
    fileName: filename,
    bytes: bytes,
    type: ext == null ? FileType.any : FileType.custom,
    allowedExtensions: ext == null ? null : [ext],
  );
  if (path == null) return false;
  // Desktop pickers only return the path; phones already wrote the bytes.
  if (!Platform.isAndroid && !Platform.isIOS) {
    await File(path).writeAsBytes(bytes, flush: true);
  }
  return true;
}

/// Share: the system share sheet (WhatsApp, email, Drive...), with the file
/// attached under its real name.
Future<void> shareFile(Uint8List bytes, String filename, String mimeType,
    {String? subject, String? text}) async {
  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/$filename');
  await file.writeAsBytes(bytes, flush: true);
  await SharePlus.instance.share(ShareParams(
    files: [XFile(file.path, mimeType: mimeType, name: filename)],
    subject: subject,
    text: text,
  ));
}
