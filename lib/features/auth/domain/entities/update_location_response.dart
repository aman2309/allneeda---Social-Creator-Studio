/// Update location response entity
class UpdateLocationResponse {
  const UpdateLocationResponse({
    this.success,
    this.message,
    this.data,
  });

  final bool? success;
  final String? message;
  final Map<String, dynamic>? data;
}

