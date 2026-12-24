// AOS26: the result of a call that can fail, without throwing.
//
// Repositories and the API client return a Result so every caller has to
// handle the failure case (Flutter app architecture guide, "Result" pattern).

import '../domain/models/app_error.dart';

/// Either [Ok] with a value or [Failure] with what went wrong.
sealed class Result<T> {
  const Result();

  const factory Result.ok(T value) = Ok<T>._;

  const factory Result.failure(AppError error) = Failure<T>._;
}

final class Ok<T> extends Result<T> {
  const Ok._(this.value);

  final T value;

  @override
  String toString() => 'Result<$T>.ok($value)';
}

final class Failure<T> extends Result<T> {
  const Failure._(this.error);

  final AppError error;

  @override
  String toString() => 'Result<$T>.failure($error)';
}
