// AOS26: the newest version of this app, as set on the server.

class NewestVersion {
  const NewestVersion({required this.version, required this.downloadUrl});

  /// Like "1.2.0".
  final String version;

  /// The page families download it from.
  final Uri downloadUrl;

  /// 1.10.0 is newer than 1.9.0. A version that can't be read is never newer.
  bool isNewerThan(String installed) {
    final mine = _numbers(installed);
    final newest = _numbers(version);
    if (mine == null || newest == null) return false;
    for (var i = 0; i < 3; i++) {
      if (newest[i] != mine[i]) return newest[i] > mine[i];
    }
    return false;
  }

  /// Also reads "v1.2.0", "1.2" and pubspec.yaml's "1.2.0+3": an installed app
  /// can't be changed any more when someone types it differently.
  static List<int>? _numbers(String version) {
    final match = RegExp(r'^v?(\d+)\.(\d+)(?:\.(\d+))?(?:\+\d+)?$').firstMatch(version.trim());
    return match == null ? null : [for (var i = 1; i <= 3; i++) int.parse(match.group(i) ?? '0')];
  }

  /// Null when the server has nothing to tell. Throws when the answer isn't
  /// our server's, such as a Wi-Fi login page.
  static NewestVersion? fromJson(Map<String, dynamic> json) => switch (json['newest']) {
    {'version': final String version, 'downloadUrl': final String url} => NewestVersion(
      version: version,
      downloadUrl: Uri.parse(url),
    ),
    null when json.containsKey('newest') => null,
    _ => throw const FormatException('No newest version in the answer'),
  };
}
