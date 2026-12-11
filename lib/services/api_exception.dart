enum ApiErrorType { offline, timeout, server, parse }

class ApiException implements Exception {
  final ApiErrorType type;
  final String message;
  const ApiException(this.type, this.message);

  @override
  String toString() => message;
}
