// AOS26: whether a newer version of this app is ready. Without the Play Store
// phones don't update by themselves, so the app asks the server.

import 'package:flutter/foundation.dart';

import '../../../config/environment.dart';
import '../../../domain/models/newest_version.dart';
import '../../../utils/result.dart';
import '../../services/api/api_client.dart';
import '../../services/external_link_service.dart';

class AppUpdateRepository extends ChangeNotifier {
  AppUpdateRepository({required ApiClient apiClient, required this._links}) : _api = apiClient;

  final ApiClient _api;
  final ExternalLinkService _links;

  NewestVersion? _newest;

  /// The page to download the newer version from, or null when this is the
  /// newest.
  Uri? get downloadPage =>
      _newest?.isNewerThan(Environment.appVersion) ?? false ? _newest!.downloadUrl : null;

  /// Asks the server. When that fails the app just goes on as it was.
  Future<void> check() async {
    if (await _api.getNewestVersion() case Ok(:final value)) {
      _newest = value;
      notifyListeners();
    }
  }

  /// False when no app on the phone can open it.
  Future<bool> open(Uri page) => _links.open(page);

  bool _disposed = false;

  /// The check may still be on its way when the app closes.
  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
