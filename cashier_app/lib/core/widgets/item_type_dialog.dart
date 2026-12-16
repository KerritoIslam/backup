import 'package:flutter/material.dart';
import '../constants/icon_constants.dart';
import '../models/item_type.dart';
import 'icon_picker_widget.dart';

class ItemTypeDialog extends StatefulWidget {
  final ItemType? itemType; // null for create, non-null for edit

  const ItemTypeDialog({
    Key? key,
    this.itemType,
  }) : super(key: key);

  @override
  State<ItemTypeDialog> createState() => _ItemTypeDialogState();
}

class _ItemTypeDialogState extends State<ItemTypeDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  String _selectedIconName = 'category';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.itemType != null) {
      _nameController.text = widget.itemType!.name;
      _selectedIconName = widget.itemType!.iconName;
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

    return Dialog(
      child: Container(
        width: 400,
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Type Name',
                      hintText: 'Enter type name (e.g., Plastic, Glass)',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter a type name';
                      }
                      if (value.trim().length < 2) {
                        return 'Type name must be at least 2 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Icon',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ListTile(
                      leading: Icon(
                        IconConstants.getIconByName(_selectedIconName),
                        color: Theme.of(context).primaryColor,
                        size: 24,
                      ),
                      title: Text(_selectedIconName),
                      trailing: const Icon(Icons.arrow_drop_down),
                      onTap: () => _showIconPicker(),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _isLoading ? null : _saveItemType,
                  child: _isLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(isEditing ? 'Update' : 'Create'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showIconPicker() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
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
    );
  }

  Future<void> _saveItemType() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final name = _nameController.text.trim();
      
      // Return the result to the parent widget
      Navigator.of(context).pop({
        'name': name,
        'iconName': _selectedIconName,
        'isEditing': widget.itemType != null,
        'itemType': widget.itemType,
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
} 