import 'package:flutter/services.dart';

/// Saves files to the phone's public Downloads folder (Android MediaStore).
class Files {
  static const _ch = MethodChannel('dlcc/files');

  /// Returns a content URI that [open] can show, or null if the file was
  /// saved but cannot be opened from the app. Throws [PlatformException]
  /// if it could not be saved.
  static Future<String?> saveToDownloads(String name, String mime, Uint8List bytes) =>
      _ch.invokeMethod<String>('saveToDownloads', {'name': name, 'mime': mime, 'bytes': bytes});

  /// Opens a saved file in the phone's viewer. False if no app can open it.
  static Future<bool> open(String uri, String mime) async =>
      await _ch.invokeMethod<bool>('open', {'uri': uri, 'mime': mime}) ?? false;
}
