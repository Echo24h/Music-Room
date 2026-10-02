import './app_error.dart';

abstract class DomainErrorMessages {
  static const noResponse = 'No response received from server';

  static const validationFailed = 'Validation failed for {field}: {reason}';
}

class NoResponseError extends DomainError {
  const NoResponseError(super.message, {super.originalError, super.stackTrace});
}

class ValidationFailedError extends DomainError {
  const ValidationFailedError(
    super.message, {
    super.originalError,
    super.stackTrace,
  });

  factory ValidationFailedError.create(
    String field,
    String reason, [
    Error? error,
    StackTrace? trace,
  ]) =>
      AppError.createFormatted(
        DomainErrorMessages.validationFailed,
        {'field': field, 'reason': reason},
        ValidationFailedError.new,
        error,
        trace,
      );
}
