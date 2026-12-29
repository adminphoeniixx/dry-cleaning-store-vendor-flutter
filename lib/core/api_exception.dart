class ApiException implements Exception {
  ApiException(
    this.message, {
    this.statusCode,
    this.errors = const {},
    this.data = const {},
  });
  final String message;
  final int? statusCode;
  final Map<String, dynamic> errors;
  final Map<String, dynamic> data;
  @override
  String toString() => message;
}
