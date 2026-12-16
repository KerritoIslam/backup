import 'package:flutter/material.dart';
import '../../../../core/models/item_type.dart';
import '../../../../core/services/item_types_service.dart';
import '../../../../core/widgets/type_form_dialog.dart';
import '../../../../core/constants/icon_constants.dart';
import '../controllers/type_form_controller.dart';

class ItemTypesPage extends StatefulWidget {
  const ItemTypesPage({Key? key}) : super(key: key);

  @override
  State<ItemTypesPage> createState() => _ItemTypesPageState();
}

class _ItemTypesPageState extends State<ItemTypesPage> {
  final ItemTypesService _itemTypesService = ItemTypesService();
  final TypeFormController _formController = TypeFormController();

  // Local list for optimistic UI update
  List<ItemType> _localTypes = [];
  bool _hasLocalTypes = false;

  @override
  void dispose() {
    _formController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Item Types'),
        actions: [
          IconButton(
            onPressed: _showCreateDialog,
            icon: const Icon(Icons.add),
            tooltip: 'Add New Type',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add Type'),
        backgroundColor: Theme.of(context).primaryColor,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      body: StreamBuilder<List<ItemType>>(
        stream: _itemTypesService.getItemTypes(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading item types',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    snapshot.error.toString(),
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          final itemTypes = snapshot.data ?? [];

          // Sync local list with backend if not using local override
          if (!_hasLocalTypes) {
            _localTypes = List<ItemType>.from(itemTypes);
          }

          if (_localTypes.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.category_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No item types yet',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Create your first item type to get started',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[500],
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: _showCreateDialog,
                    icon: const Icon(Icons.add),
                    label: const Text('Create First Type'),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _localTypes.length,
            itemBuilder: (context, index) {
              final itemType = _localTypes[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: CircleAvatar(
                    radius: 24,
                    backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                    child: Icon(
                      IconConstants.getIconByName(itemType.iconName),
                      color: Theme.of(context).primaryColor,
                      size: 24,
                    ),
                  ),
                  title: Text(
                    itemType.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(
                        '${itemType.itemCount} item${itemType.itemCount == 1 ? '' : 's'}',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          itemType.iconName.replaceAll('_', ' ').toUpperCase(),
                          style: TextStyle(
                            color: Colors.grey[700],
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Edit Button
                      IconButton(
                        onPressed: () => _showEditDialog(itemType),
                        icon: const Icon(Icons.edit, size: 20, color: Colors.blue),
                        tooltip: 'Edit Type',
                        style: IconButton.styleFrom(
                          minimumSize: const Size(44, 44),
                          padding: const EdgeInsets.all(8),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Delete Button
                      IconButton(
                        onPressed: () => _showDeleteDialog(itemType, index),
                        icon: const Icon(Icons.delete, size: 20, color: Colors.red),
                        tooltip: 'Delete Type',
                        style: IconButton.styleFrom(
                          minimumSize: const Size(44, 44),
                          padding: const EdgeInsets.all(8),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showCreateDialog() {
    _formController.setEditingType(null);
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => ListenableBuilder(
        listenable: _formController,
        builder: (context, child) => TypeFormDialog(
          onSubmit: _handleFormSubmit,
          isLoading: _formController.isLoading,
        ),
      ),
    );
  }

  void _showEditDialog(ItemType itemType) {
    _formController.setEditingType(itemType);
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => ListenableBuilder(
        listenable: _formController,
        builder: (context, child) => TypeFormDialog(
          itemType: itemType,
          onSubmit: _handleFormSubmit,
          isLoading: _formController.isLoading,
        ),
      ),
    );
  }

  Future<void> _handleFormSubmit(String name, String iconName, List<String> itemIds) async {
    // Update the controller with the values from the dialog
    _formController.nameController.text = name;
    _formController.selectedIconName = iconName;
    _formController.setSelectedItems(itemIds);
    
    final success = await _formController.submitForm();
    
    if (success) {
      if (mounted) {
        setState(() {
          _hasLocalTypes = false; // Resync from backend after add/edit
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _formController.editingType != null 
                ? 'Item type updated successfully' 
                : 'Item type created successfully'
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_formController.errorMessage ?? 'An error occurred'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    }
  }

  void _showDeleteDialog(ItemType itemType, [int? index]) {
    final hasItems = itemType.itemCount > 0;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            Icon(
              Icons.delete_forever,
              color: Colors.red,
              size: 28,
            ),
            const SizedBox(width: 8),
            const Text('Delete Item Type'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Are you sure you want to delete "${itemType.name}"?',
              style: const TextStyle(fontSize: 16),
            ),
            if (hasItems) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      color: Colors.orange[700],
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'This type has ${itemType.itemCount} associated item${itemType.itemCount == 1 ? '' : 's'}. They will be unlinked from this type but not deleted.',
                        style: TextStyle(
                          color: Colors.orange[700],
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 8),
            const Text(
              'This action cannot be undone.',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 14,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await _deleteItemType(itemType, index);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteItemType(ItemType itemType, [int? index]) async {
    // Optimistically remove from local list
    int removeIndex = index ?? _localTypes.indexWhere((t) => t.id == itemType.id);
    ItemType? removed;
    if (removeIndex != -1) {
      removed = _localTypes.removeAt(removeIndex);
      setState(() {
        _hasLocalTypes = true;
      });
    }
    try {
      await _itemTypesService.deleteItemType(itemType.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${itemType.name} deleted successfully'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    } catch (e) {
      // Re-add if failed
      if (removed != null) {
        _localTypes.insert(removeIndex, removed);
        setState(() {});
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting item type: \\${e.toString()}'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    }
  }
} 