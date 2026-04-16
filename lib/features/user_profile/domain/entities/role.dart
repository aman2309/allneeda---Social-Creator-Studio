/// Role entity
class Role {
  const Role({
    required this.id,
    required this.name,
    required this.status,
    required this.roleId,
    this.createdBy,
    this.updatedBy,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String name;
  final bool status;
  final int roleId;
  final int? createdBy;
  final int? updatedBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;
}
