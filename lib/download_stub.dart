import 'dart:typed_data';

/// Non-web platforms never call this.
void downloadPng(Uint8List bytes, String filename) {
  throw UnsupportedError('download is only available on the web');
}
