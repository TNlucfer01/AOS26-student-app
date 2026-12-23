// AOS26: opens links outside the app: the phone, WhatsApp.

import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

abstract class ExternalLinkService {
  /// Opens [url] in another app. Returns false when nothing could open it.
  Future<bool> open(Uri url);
}

class UrlLauncherLinkService implements ExternalLinkService {
  @override
  Future<bool> open(Uri url) async {
    try {
      return await launchUrl(url, mode: LaunchMode.externalApplication);
    } on PlatformException {
      return false; // Android says "no app for this" with an error
    }
  }
}
