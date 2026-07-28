import 'dart:typed_data';

import 'pdf_download_stub.dart'
    if (dart.library.html) 'pdf_download_web.dart' as impl;

/// Saves a PDF to disk (web: browser download; other platforms: share sheet).
Future<void> savePdfBytes(Uint8List bytes, String filename) {
  return impl.savePdfBytes(bytes, filename);
}
