import 'dart:io';
import 'dart:math' as math;

/// Configurable retry policy with exponential backoff and randomized full jitter
/// to prevent thundering herd / retry storms when network connectivity recovers.
class HydrationRetryPolicy {
  final int maxRetries;
  final Duration initialDelay;
  final Duration maxDelay;
  final double backoffMultiplier;
  final math.Random _random;

  HydrationRetryPolicy({
    this.maxRetries = 5,
    this.initialDelay = const Duration(seconds: 2),
    this.maxDelay = const Duration(minutes: 5),
    this.backoffMultiplier = 2.0,
    math.Random? random,
  }) : _random = random ?? math.Random();

  /// Computes the next retry timestamp with full randomized jitter:
  /// delay = uniform_random(0, min(maxDelay, initialDelay * (multiplier ^ retryCount)))
  DateTime computeNextRetry(int currentRetryCount, {DateTime? baseTime}) {
    final now = baseTime ?? DateTime.now();
    final count = math.max(0, currentRetryCount);
    final expMs = initialDelay.inMilliseconds *
        math.pow(backoffMultiplier, count).toDouble();
    final cappedMs = math.min(expMs, maxDelay.inMilliseconds.toDouble());
    final jitterFactor = _random.nextDouble();
    final jitteredMs = (jitterFactor * cappedMs).round();

    return now.add(Duration(milliseconds: jitteredMs));
  }

  /// Classifies whether [error] is transient (network loss, timeout, 5xx)
  /// or permanent (400, 401, 403, 404).
  bool isTransientError(Object error) {
    if (error is HttpException) {
      final msg = error.message.toLowerCase();
      final uri = error.uri?.toString().toLowerCase() ?? '';
      final combined = '$msg $uri';

      // Authoritative client/resource errors are permanent
      if (combined.contains('404') ||
          combined.contains('401') ||
          combined.contains('403') ||
          combined.contains('400')) {
        return false;
      }
    }

    if (error is FormatException) {
      // Corrupt payload or JSON parse errors are not resolved by immediate retry
      return false;
    }

    return true;
  }
}
