// AOS26: what a page shows when a Command failed.

import '../../domain/models/app_error.dart';
import '../../domain/models/freshness.dart';
import '../../utils/command.dart';

extension CommandError on Command<Object?> {
  /// For a page that shows what this command loaded, while it has nothing yet.
  Freshness get freshness => switch (error) {
    final error? => whyNotLoaded(error),
    null => const Loading(),
  };

  /// The words for the last failure, a fallback for unexpected errors, or null
  /// if the command has not failed.
  String? get errorMessage => switch (error) {
    AppError(:final message) => message,
    null => null,
    _ => defaultErrorMessage,
  };

  /// The words under the box [field], or null.
  String? fieldError(String field) => switch (error) {
    WrongField(field: final wrong, :final message) when wrong == field => message,
    _ => null,
  };
}
