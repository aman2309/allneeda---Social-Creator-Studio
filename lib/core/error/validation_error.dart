/// Represents a single validation error for a field
class ValidationError {
  const ValidationError({
    required this.field,
    required this.message,
    this.value,
  });

  final String field;
  final String message;
  final dynamic value;

  @override
  String toString() => message;
}
