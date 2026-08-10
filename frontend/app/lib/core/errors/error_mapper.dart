import 'package:app/core/errors/app_error.dart';
import 'server_errors.dart';

class ErrorMapper {
  static AppError from(Object error, [StackTrace? stackTrace]) {
    // Example using standard Dart exceptions. 
    // Replace these checks with gRPC (GrpcError) or Dio (DioException) checks if applicable.
    
    if (error is FormatException) {
      return UnknownError('Data parsing failed', originalError: error, stackTrace: stackTrace);
    }
    
    // Simulate catching a specific server exception
    if (error.toString().contains('SocketException')) {
      return NetworkError('No internet connection', originalError: error, stackTrace: stackTrace);
    }
    
    if (error.toString().contains('401')) {
      return UnauthorizedError('Session expired. Please log in again.', originalError: error, stackTrace: stackTrace);
    }

    return UnknownError('An unexpected error occurred', originalError: error, stackTrace: stackTrace);
  }

  /// Maps WebSocket/HTTP status codes and messages into domain exceptions.
  static AppError fromServerError(int statusCode, String? errorMessage) {
    final message = errorMessage ?? 'An unknown server error occurred.';

    switch (statusCode) {
      case 400:
        return BadRequestException(message);
      case 401:
        return UnauthorizedException(message);
      case 403:
        return ForbiddenException(message);
      case 404:
        return NotFoundException(message);
      case 408:
        return TimeoutException(message);
      case 429:
        return RateLimitException(message);
      case 500:
      case 502:
      case 503:
        return InternalServerException(message);
      default:
        return ServerException(statusCode, message);
    }
  }
}