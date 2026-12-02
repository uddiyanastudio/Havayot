import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'download_stub.dart' if (dart.library.js_interop) 'download_web.dart';

const _channel = MethodChannel('hevayot/wallpaper');

/// Android: sets [png] as the home-screen wallpaper.
/// Web: downloads the image (browsers cannot change the phone wallpaper).
/// Returns true on success.
Future<bool> saveAsWallpaper(Uint8List png) async {
  if (kIsWeb) {
    try {
      downloadPng(png, 'my_beings_today.png');
      return true;
    } catch (_) {
      return false;
    }
  }
  try {
    return (await _channel.invokeMethod<bool>('setWallpaper', png)) ?? false;
  } catch (_) {
    return false;
  }
}

/// Opens the system share sheet with [png] attached. On the web, falls back to
/// downloading the image when the browser cannot share files.
Future<void> shareImage(Uint8List png) async {
  final XFile file;
  if (kIsWeb) {
    file = XFile.fromData(png, mimeType: 'image/png', name: 'my_beings_today.png');
  } else {
    final dir = await getTemporaryDirectory();
    final f = File('${dir.path}/my_beings_today.png');
    await f.writeAsBytes(png, flush: true);
    file = XFile(f.path, mimeType: 'image/png');
  }
  try {
    await SharePlus.instance.share(ShareParams(files: [file]));
  } catch (_) {
    if (kIsWeb) {
      downloadPng(png, 'my_beings_today.png');
    } else {
      rethrow;
    }
  }
}
