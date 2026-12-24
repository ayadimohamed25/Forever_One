import 'dart:js_interop';
import 'dart:typed_data';
import 'package:share_plus/share_plus.dart';
import 'package:web/web.dart' as web;

String _blobUrl(Uint8List bytes, String mimeType) => web.URL.createObjectURL(
      web.Blob([bytes.toJS].toJS, web.BlobPropertyBag(type: mimeType)),
    );

/// Web: the director report is handed over as a download.
Future<void> saveAndOpenFile(
    Uint8List bytes, String filename, String mimeType) async {
  await downloadFile(bytes, filename, mimeType);
}

/// Web: open the file in a new tab (the browser's PDF viewer). If a popup
/// blocker stops the tab, it falls back to a download.
Future<void> openFile(
    Uint8List bytes, String filename, String mimeType) async {
  final url = _blobUrl(bytes, mimeType);
  final tab = web.window.open(url, '_blank');
  if (tab == null) {
    await downloadFile(bytes, filename, mimeType);
  }
  // Give the tab a moment to load before freeing it.
  Future.delayed(const Duration(minutes: 2), () => web.URL.revokeObjectURL(url));
}

/// Web: hand the bytes to the browser as a download under [filename].
Future<bool> downloadFile(
    Uint8List bytes, String filename, String mimeType) async {
  final url = _blobUrl(bytes, mimeType);
  final anchor = web.document.createElement('a') as web.HTMLAnchorElement
    ..href = url
    ..download = filename
    ..style.display = 'none';
  web.document.body?.append(anchor);
  anchor.click();
  anchor.remove();
  // Give the browser a moment to start the download before freeing it.
  Future.delayed(const Duration(seconds: 30), () => web.URL.revokeObjectURL(url));
  return true;
}

/// Web: the browser's share sheet where it has one (phones, Edge, Safari);
/// elsewhere share_plus falls back to a download.
Future<void> shareFile(Uint8List bytes, String filename, String mimeType,
    {String? subject, String? text}) async {
  await SharePlus.instance.share(ShareParams(
    files: [XFile.fromData(bytes, mimeType: mimeType, name: filename)],
    fileNameOverrides: [filename],
    subject: subject,
    text: text,
  ));
}
