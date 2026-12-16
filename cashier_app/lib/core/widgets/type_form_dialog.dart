import 'package:flutter/material.dart';
import '../models/item_type.dart';
import '../constants/icon_constants.dart';
import 'icon_picker_widget.dart';
import '../../features/stock/application/pages/item_selection_page.dart';
import '../../services/itemsdatabase.dart';

class TypeFormDialog extends StatefulWidget {
  final ItemType? itemType; // null for create, non-null for edit
  final Function(String name, String iconName, List<String> itemIds) onSubmit;
  final bool isLoading;

  const TypeFormDialog({
    Key? key,
    this.itemType,
    required this.onSubmit,
    this.isLoading = false,
  }) : super(key: key);

  @override
  State<TypeFormDialog> createState() => _TypeFormDialogState();
}

class _TypeFormDialogState extends State<TypeFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String _selectedIconName = 'category';
  bool _isIconPickerOpen = false;
  List<String> _selectedItemIds = [];
  String? _itemSelectionError;

  @override
  void initState() {
    super.initState();
    if (widget.itemType != null) {
      _nameController.text = widget.itemType!.name;
      _selectedIconName = widget.itemType!.iconName;
      _fetchAndSetSelectedItemsForType(widget.itemType!.id);
    }
  }

  void _fetchAndSetSelectedItemsForType(String typeId) async {
    final db = await DatabaseService().itemCollection.get();
    final items = db.docs;
    final selectedIds = <String>[];
    for (final doc in items) {
      final data = doc.data() as Map<String, dynamic>;
      final typeIds = (data['typeIds'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [];
      if (typeIds.contains(typeId)) {
        selectedIds.add(doc.id);
      }
    }
    if (mounted) {
      setState(() {
        _selectedItemIds = selectedIds;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.itemType != null;
    final title = isEditing ? 'Edit Item Type' : 'Create Item Type';
    final buttonText = isEditing ? 'Update Type' : 'Create Type';

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        width: 500,
        constraints: const BoxConstraints(maxHeight: 700),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.1),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isEditing ? Icons.edit : Icons.add_circle_outline,
                    color: Theme.of(context).primaryColor,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),
            
            // Form Content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Type Name Field
                      TextFormField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          labelText: 'Type Name',
                          hintText: 'Enter type name (e.g., Plastic, Glass, Water)',
                          prefixIcon: const Icon(Icons.label),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: Theme.of(context).primaryColor,
                              width: 2,
                            ),
                          ),
                        ),
                        validator: (value) {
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
                        },
                        textInputAction: TextInputAction.next,
                        onChanged: (value) {
                          if (_formKey.currentState != null) {
                            _formKey.currentState!.validate();
                          }
                        },
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Icon Selection Section
                      Text(
                        'Select Icon',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      
                      // Current Icon Display
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Theme.of(context).primaryColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                IconConstants.getIconByName(_selectedIconName),
                                color: _getIconColor(_selectedIconName),
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _selectedIconName.replaceAll('_', ' ').toUpperCase(),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w500,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    'Current selection',
                                    style: TextStyle(
                                      color: Colors.grey[600],
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ElevatedButton.icon(
                              onPressed: () => _showIconPicker(),
                              icon: const Icon(Icons.photo_library, size: 18),
                              label: const Text('Change'),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Item Selection Section
                      Text(
                        'Select Items (Required)',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'You must select at least one item for this type. Tap below to choose.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 12),
                      
                      // Item Selection Button
                      GestureDetector(
                        onTap: () async {
                          final result = await Navigator.of(context).push<List<String>>(
                            MaterialPageRoute(
                              builder: (context) => ItemSelectionPage(
                                selectedItemIds: _selectedItemIds,
                                typeName: _nameController.text.trim(),
                              ),
                            ),
                          );
                          if (result != null) {
                            setState(() {
                              _selectedItemIds = result;
                              _itemSelectionError = null;
                            });
                          }
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: _itemSelectionError != null ? Colors.red : Colors.grey.shade300,
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.circular(12),
                            color: Colors.grey[50],
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.list_alt, color: Theme.of(context).primaryColor),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  _selectedItemIds.isEmpty
                                    ? 'Tap to select items'
                                    : '${_selectedItemIds.length} item${_selectedItemIds.length == 1 ? '' : 's'} selected',
                                  style: TextStyle(
                                    color: _selectedItemIds.isEmpty
                                        ? Colors.grey[500]
                                        : Theme.of(context).primaryColor,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                              if (_selectedItemIds.isNotEmpty)
                                Icon(Icons.check_circle, color: Theme.of(context).primaryColor),
                            ],
                          ),
                        ),
                      ),
                      if (_itemSelectionError != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8, left: 4),
                          child: Text(
                            _itemSelectionError!,
                            style: const TextStyle(color: Colors.red, fontSize: 13),
                          ),
                        ),
                      
                      const SizedBox(height: 24),
                      
                      // Action Buttons
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: widget.isLoading ? null : () => Navigator.of(context).pop(),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text('Cancel'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton(
                              onPressed: widget.isLoading ? null : _submitForm,
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: widget.isLoading
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    )
                                  : Text(buttonText),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showIconPicker() {
    setState(() {
      _isIconPickerOpen = true;
    });

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          children: [
            // Handle bar
            Container(
              margin: const EdgeInsets.only(top: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            
            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.photo_library),
                  const SizedBox(width: 8),
                  Text(
                    'Select Icon',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Done'),
                  ),
                ],
              ),
            ),
            
            // Icon picker
            Expanded(
              child: IconPickerWidget(
                selectedIconName: _selectedIconName,
                onIconSelected: (iconName) {
                  setState(() {
                    _selectedIconName = iconName;
                  });
                  Navigator.of(context).pop();
                },
              ),
            ),
          ],
        ),
      ),
    ).then((_) {
      setState(() {
        _isIconPickerOpen = false;
      });
    });
  }

  void _submitForm() {
    // Validate the form
    final valid = _formKey.currentState!.validate();
    if (!valid) return;

    // Validate item selection
    if (_selectedItemIds.isEmpty) {
      setState(() {
        _itemSelectionError = 'Please select at least one item for this type.';
      });
      return;
    }

    final name = _nameController.text.trim();
    
    // Call the onSubmit callback with the form data
    widget.onSubmit(name, _selectedIconName, _selectedItemIds);
    
    // Close the dialog after submission
    Navigator.of(context).pop();
  }

  Color _getIconColor(String iconName) {
    // You can implement a color system for icons here
    return Theme.of(context).primaryColor;
  }
} 