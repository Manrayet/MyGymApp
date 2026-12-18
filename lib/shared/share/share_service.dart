import 'package:share_plus/share_plus.dart';

/// Thin wrapper around share_plus so the rest of the app never depends on its
/// API directly. Written for share_plus >= 11 (`SharePlus.instance`).
/// On share_plus 10.x use `Share.share(text, subject: subject)` instead.
abstract final class ShareService {
  static Future<void> shareText(String text, {String? subject}) async {
    await SharePlus.instance.share(ShareParams(text: text, subject: subject));
  }
}
