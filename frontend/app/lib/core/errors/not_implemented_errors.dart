import './app_error.dart';

abstract class NotImplementedMessages {
  static const featureNotImplemented = 'This feature is not implemented yet.';
  static const needsOverride = 'Default implementation. Override this method before using it.';
  static const unsupportedType = 'This type does not support this operation, but the method is included for interface conformance.';
}

class FeatureNotImplementedError extends NotImplementedError {
  const FeatureNotImplementedError({super.originalError, super.stackTrace})
      : super(NotImplementedMessages.featureNotImplemented);
}

class NeedsOverrideError extends NotImplementedError {
  const NeedsOverrideError({super.originalError, super.stackTrace})
      : super(NotImplementedMessages.needsOverride);
}

class UnsupportedTypeError extends NotImplementedError {
  const UnsupportedTypeError({super.originalError, super.stackTrace})
      : super(NotImplementedMessages.unsupportedType);
}