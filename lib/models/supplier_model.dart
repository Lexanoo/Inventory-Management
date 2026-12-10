class SupplierModel {
  final int? id;
  final String name;
  final String email;
  final String phone;
  final String address;
  final String? contactPerson;
  final bool autoReorderEnabled;
  final int? reorderThreshold;
  final DateTime createdAt;

  SupplierModel({
    this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.address = '',
    this.contactPerson,
    this.autoReorderEnabled = false,
    this.reorderThreshold,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'address': address,
      'contact_person': contactPerson,
      'auto_reorder_enabled': autoReorderEnabled ? 1 : 0,
      'reorder_threshold': reorderThreshold,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory SupplierModel.fromMap(Map<String, dynamic> map) {
    return SupplierModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      email: map['email'] as String,
      phone: map['phone'] as String,
      address: map['address'] as String? ?? '',
      contactPerson: map['contact_person'] as String?,
      autoReorderEnabled: (map['auto_reorder_enabled'] as int) == 1,
      reorderThreshold: map['reorder_threshold'] as int?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}

