class ClientEntity {
  final String id;
  final String title;
  final String? phone;
  final List<dynamic>? editedItems;
  final double? dept;

  const ClientEntity({
    required this.id,
    required this.title,
    this.phone,
    this.editedItems,
    this.dept,
  });

  // Copy with method for immutable updates
  ClientEntity copyWith({
    String? id,
    String? title,
    String? phone,
    List<dynamic>? editedItems,
    double? dept,
  }) {
    return ClientEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      phone: phone ?? this.phone,
      editedItems: editedItems ?? this.editedItems,
      dept: dept ?? this.dept,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ClientEntity && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'ClientEntity(id: $id, title: $title, dept: $dept)';
  }
} 