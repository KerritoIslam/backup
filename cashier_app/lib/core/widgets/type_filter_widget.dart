import 'package:flutter/material.dart';
import '../models/item_type.dart';
import '../constants/icon_constants.dart';

class TypeFilterWidget extends StatelessWidget {
  final List<ItemType> itemTypes;
  final List<String> selectedTypeIds;
  final Function(List<String>) onSelectionChanged;
  final VoidCallback? onAddNewType;
  final bool showAllOption;

  const TypeFilterWidget({
    Key? key,
    required this.itemTypes,
    required this.selectedTypeIds,
    required this.onSelectionChanged,
    this.onAddNewType,
    this.showAllOption = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (itemTypes.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Icon(
                Icons.filter_list,
                size: 20,
                color: Theme.of(context).primaryColor,
              ),
              const SizedBox(width: 8),
              Text(
                'Filter by Type',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              if (selectedTypeIds.isNotEmpty)
                TextButton(
                  onPressed: () => onSelectionChanged([]),
                  child: const Text('Clear All'),
                ),
            ],
          ),
        ),
        Container(
          height: 50,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              if (showAllOption)
                _buildFilterChip(
                  context,
                  id: 'all',
                  name: 'All Items',
                  icon: Icons.all_inclusive,
                  isSelected: selectedTypeIds.isEmpty,
                  onTap: () => onSelectionChanged([]),
                ),
              ...itemTypes.map((type) => _buildFilterChip(
                context,
                id: type.id,
                name: type.name,
                icon: IconConstants.getIconByName(type.iconName),
                isSelected: selectedTypeIds.contains(type.id),
                onTap: () {
                  final newSelection = List<String>.from(selectedTypeIds);
                  if (newSelection.contains(type.id)) {
                    newSelection.remove(type.id);
                  } else {
                    newSelection.add(type.id);
                  }
                  onSelectionChanged(newSelection);
                },
              )),
              if (onAddNewType != null)
                _buildAddNewTypeChip(context),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(
    BuildContext context, {
    required String id,
    required String name,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        selected: isSelected,
        onSelected: (_) => onTap(),
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? Colors.white : Theme.of(context).primaryColor,
            ),
            const SizedBox(width: 4),
            Text(
              name,
              style: TextStyle(
                color: isSelected ? Colors.white : null,
                fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
              ),
            ),
          ],
        ),
        selectedColor: Theme.of(context).primaryColor,
        checkmarkColor: Colors.white,
        backgroundColor: Colors.grey[100],
        side: BorderSide(
          color: isSelected 
              ? Theme.of(context).primaryColor 
              : Colors.grey[300]!,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }

  Widget _buildAddNewTypeChip(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        selected: false,
        onSelected: (_) => onAddNewType?.call(),
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.add_circle_outline,
              size: 16,
              color: Theme.of(context).primaryColor,
            ),
            const SizedBox(width: 4),
            Text(
              'Add Type',
              style: TextStyle(
                color: Theme.of(context).primaryColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
        side: BorderSide(
          color: Theme.of(context).primaryColor.withOpacity(0.3),
          width: 1.5,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        elevation: 0,
        pressElevation: 2,
      ),
    );
  }
} 