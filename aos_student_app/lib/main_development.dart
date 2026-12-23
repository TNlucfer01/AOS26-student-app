// AOS26: Student app against the server running on this PC
// (`npm run dev` in back/ of TNlucfer01/AOS26).
//
//   flutter run -t lib/main_development.dart

import 'config/environment.dart';
import 'main.dart';

void main() => runStudentApp(apiBaseUrl: Environment.developmentApiUrl);
