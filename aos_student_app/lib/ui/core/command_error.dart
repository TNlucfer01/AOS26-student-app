// AOS26: what a page shows when a Command failed.

import '../../domain/models/app_error.dart';
import '../../utils/command.dart';

extension CommandError on Command<Object?> {
  /// The words for the last failure, or null if the command has not failed.
  String? get errorMessage => error?.message;

  /// The words under the box [field], or null.
  String? fieldError(String field) => switch (error) {
    WrongField(field: final wrong, :final message) when wrong == field => message,
    _ => null,
  };
}
