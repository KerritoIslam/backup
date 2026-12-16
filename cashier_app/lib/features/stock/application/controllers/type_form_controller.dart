import 'package:flutter/material.dart';
import '../../../../core/models/item_type.dart';
import '../../../../core/services/item_types_service.dart';

class TypeFormController extends ChangeNotifier {
  final ItemTypesService _itemTypesService = ItemTypesService();
  
  final TextEditingController nameController = TextEditingController();
  String selectedIconName = 'category';
  List<String> selectedItemIds = [];
  
  ItemType? editingType;
  bool isLoading = false;
  String? errorMessage;

  // Validation
  bool get isValid => nameController.text.trim().isNotEmpty && 
                     nameController.text.trim().length >= 2 &&
                     nameController.text.trim().length <= 50;

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  void setEditingType(ItemType? type) {
    editingType = type;
    if (type != null) {
      nameController.text = type.name;
      selectedIconName = type.iconName;
      // Load associated items for editing
      _loadAssociatedItems(type.id);
    } else {
      nameController.clear();
      selectedIconName = 'category';
      selectedItemIds = [];
    }
    notifyListeners();
  }

  Future<void> _loadAssociatedItems(String typeId) async {
    try {
      final itemIds = await _itemTypesService.getItemsForType(typeId);
      selectedItemIds = itemIds;
      notifyListeners();
    } catch (e) {
      print('Error loading associated items: $e');
      selectedItemIds = [];
      notifyListeners();
    }
  }

  void setSelectedIcon(String iconName) {
    selectedIconName = iconName;
    notifyListeners();
  }

  void setSelectedItems(List<String> itemIds) {
    selectedItemIds = itemIds;
    notifyListeners();
  }

  // Validate form
  String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter a type name';
    }
    if (value.trim().length < 2) {
      return 'Type name must be at least 2 characters';
    }
    if (value.trim().length > 50) {
      return 'Type name must be less than 50 characters';
    }
    return null;
  }

  Future<bool> submitForm() async {
    if (nameController.text.trim().isEmpty) {
      errorMessage = 'Please enter a type name';
      notifyListeners();
      return false;
    }

    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final name = nameController.text.trim();
      
      if (editingType != null) {
        // Update existing type with item associations
        await _itemTypesService.updateItemType(
          editingType!.id,
          name,
          selectedIconName,
          itemIds: selectedItemIds,
        );
      } else {
        // Create new type with item associations
        await _itemTypesService.createItemType(
          name,
          selectedIconName,
          itemIds: selectedItemIds,
        );
      }

      isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      isLoading = false;
      errorMessage = 'Error: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  // Set loading state
  void setLoading(bool loading) {
    isLoading = loading;
    notifyListeners();
  }

  // Clear error
  void clearError() {
    errorMessage = null;
    notifyListeners();
  }
} 