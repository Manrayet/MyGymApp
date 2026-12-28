import 'dart:ui' show Rect;

import 'package:share_plus/share_plus.dart';

/// Thin wrapper around share_plus so the rest of the app never depends on its
/// API directly (share_plus >= 11, `SharePlus.instance`).
abstract final class ShareService {
  static Future<void> shareText(String text, {String? subject}) async {
    await SharePlus.instance.share(ShareParams(text: text, subject: subject));
  }

  /// [origin] anchors the share popover on iPad.
  static Future<void> shareImage(String path, {Rect? origin}) =>
      shareFile(path, mimeType: 'image/png', origin: origin);

  static Future<void> shareFile(
    String path, {
    required String mimeType,
    Rect? origin,
  }) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(path, mimeType: mimeType)],
        sharePositionOrigin: origin,
      ),
    );
  }
}
