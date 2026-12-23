// AOS26: records the links the app tried to open.

import 'package:aos_student_app/data/services/external_link_service.dart';

class FakeExternalLinkService implements ExternalLinkService {
  final List<String> opened = [];

  /// Set false for a phone with no app that can open the link.
  bool opens = true;

  @override
  Future<bool> open(Uri url) async {
    opened.add('$url');
    return opens;
  }
}
