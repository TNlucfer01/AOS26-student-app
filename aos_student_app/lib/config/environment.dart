// AOS26: build settings for the Student app.
//
// The server address can come from the build, for example:
//   flutter run --dart-define=AOS26_API_URL=http://10.0.2.2:4000

abstract final class Environment {
  /// This app's version. Change it together with `version:` in pubspec.yaml
  /// (environment_test.dart checks it), and don't build with --build-name.
  static const appVersion = '0.1.0';

  /// Production: the shared server on Render (aos26-api).
  static const productionApiUrl = String.fromEnvironment(
    'AOS26_API_URL',
    defaultValue: 'https://aos26-api.onrender.com',
  );

  /// Development: the server running on this PC (`npm run dev` in back/,
  /// port 4000). 10.0.2.2 is the PC itself, seen from the Android emulator.
  static const developmentApiUrl = String.fromEnvironment(
    'AOS26_API_URL',
    defaultValue: 'http://10.0.2.2:4000',
  );
}
