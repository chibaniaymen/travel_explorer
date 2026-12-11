import 'dart:async';

/// One exception type for the whole UI.
/// [canRetry] is false when retrying cannot help (bad key, quota, bad request).
class ApiException implements Exception {
  ApiException(this.message, {this.canRetry = true});

  final String message;
  final bool canRetry;

  /// Turns any error (timeout, no internet, bad JSON...) into an ApiException.
  factory ApiException.from(Object error) {
    if (error is ApiException) return error;
    if (error is TimeoutException) {
      return ApiException('The server is slow, please try again');
    }
    if (error is FormatException || error is TypeError) {
      return ApiException('Unexpected data received from the server',
          canRetry: false);
    }
    return ApiException('Check your internet connection');
  }

  @override
  String toString() => message;
}
