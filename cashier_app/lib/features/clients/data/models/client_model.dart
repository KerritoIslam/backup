import 'package:cashier/features/clients/domain/entities/client_entity.dart';

class ClientModel extends ClientEntity {
  const ClientModel({
    required super.id,
    required super.title,
    super.phone,
    super.dept,
    super.editedItems,
  });

  factory ClientModel.fromJson(Map<String, dynamic> json, String id) {
    // Handle EditedItems field properly
    List<Map<String, dynamic>>? editedItems;
    final editedItemsData = json['EditedItems'];
    if (editedItemsData != null) {
      if (editedItemsData is List) {
        if (editedItemsData.isNotEmpty) {
          editedItems = editedItemsData.map((item) {
            if (item is Map<String, dynamic>) {
              return item;
            } else {
              return <String, dynamic>{};
            }
          }).toList();
        } else {
          editedItems = [];
        }
      }
    }

    return ClientModel(
      id: id,
      title: json['Title'] as String? ?? '',
      phone: json['Phone'] as String?,
      dept: (json['Dept'] as num?)?.toDouble() ?? 0.0,
      editedItems: editedItems,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Title': title,
      'Phone': phone,
      'Dept': dept,
      'EditedItems': editedItems,
    };
  }

  ClientEntity toEntity() {
    return ClientEntity(
      id: id,
      title: title,
      phone: phone,
      dept: dept,
      editedItems: editedItems,
    );
  }
} 