import 'package:cashier/base/pages/models.dart';
import 'package:flutter/material.dart';

class Picking extends StatefulWidget {
  const Picking({super.key});

  @override
  State<Picking> createState() => _PickingState();
}

class _PickingState extends State<Picking> {
  late List<Item> initItems;
  List<Item> items = [];
  bool initialised = false;
  bool showWaterOnly = false;
  bool showGlassOnly = false;
  String? parent;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterItems(String query) {
    setState(() {
      items = initItems.where((element) {
        final title = element.title.toLowerCase();
        final searchQuery = query.toLowerCase();
        return title.contains(searchQuery);
      }).toList();
    });
  }

  void _applyFilters() {
    setState(() {
      if (showWaterOnly) {
        items = initItems
            .where((element) => element.title.toLowerCase().contains('eau'))
            .toList();
      } else if (showGlassOnly) {
        items = initItems
            .where((element) => element.title.toLowerCase().contains('verre'))
            .toList();
      } else {
        items = initItems;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (!initialised) {
      initItems = (ModalRoute.of(context)!.settings.arguments
          as Map<String, dynamic>)['items'] as List<Item>;
      parent = (ModalRoute.of(context)!.settings.arguments
          as Map<String, dynamic>)['parent'] as String?;
      initItems.sort((a, b) => a.title.compareTo(b.title));
      items = initItems;
      initialised = true;
    }

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'بحث',
            border: InputBorder.none,
            hintStyle: TextStyle(color: colorScheme.onSurfaceVariant),
          ),
          style: TextStyle(color: colorScheme.onSurface),
          onChanged: _filterItems,
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.water_drop_rounded,
              color: showWaterOnly
                  ? colorScheme.primary
                  : colorScheme.onSurfaceVariant,
            ),
            onPressed: () {
              setState(() {
                showWaterOnly = !showWaterOnly;
                if (showWaterOnly) showGlassOnly = false;
                _applyFilters();
              });
            },
          ),
          IconButton(
            icon: Icon(
              Icons.wine_bar_rounded,
              color: showGlassOnly
                  ? colorScheme.primary
                  : colorScheme.onSurfaceVariant,
            ),
            onPressed: () {
              setState(() {
                showGlassOnly = !showGlassOnly;
                if (showGlassOnly) showWaterOnly = false;
                _applyFilters();
              });
            },
          ),
        ],
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 0.8,
        ),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          final isAvailable = (item.quantity ?? 0) > 0 || parent == 'pricing';

          return Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () async {
                if (parent == 'pricing') {
                  Navigator.pop(context, item);
                  return;
                }

                final result = await showDialog<Item>(
                  context: context,
                  builder: (BuildContext context) {
                    final quantityController = TextEditingController();
                    final priceController = TextEditingController(
                        text: parent == 'selling'
                            ? item.sellprice.toString()
                            : item.buyprice.toString());

                    return AlertDialog(
                      title: const Text('إضافة منتج'),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          TextField(
                            controller: quantityController,
                            decoration: const InputDecoration(
                              labelText: 'الكمية',
                              border: OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: priceController,
                            decoration: const InputDecoration(
                              labelText: 'السعر',
                              border: OutlineInputBorder(),
                              suffixText: 'DA',
                            ),
                            keyboardType: TextInputType.number,
                            onChanged: (value) {
                              if (parent == 'selling') {
                                item.sellprice = double.tryParse(value) ?? 0;
                              } else {
                                item.buyprice = double.tryParse(value) ?? 0;
                              }
                            },
                          ),
                        ],
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('إلغاء'),
                        ),
                        FilledButton(
                          onPressed: () {
                            try {
                              final quantity = int.parse(
                                  quantityController.text.isEmpty
                                      ? '1'
                                      : quantityController.text);
                              final selectedItem = Item(
                                id: item.id,
                                title: item.title,
                                sellprice: item.sellprice,
                                buyprice: item.buyprice,
                                quantity: item.quantity,
                                totalSoldQuantity: item.totalSoldQuantity,
                                lable: item.lable,
                                soldQuantity: quantity,
                              );
                              Navigator.pop(context, selectedItem);
                            } catch (e) {
                              Navigator.pop(context);
                            }
                          },
                          child: const Text('تأكيد'),
                        ),
                      ],
                    );
                  },
                );

                if (result != null) {
                  Navigator.pop(context, result);
                }
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (item.lable?.isNotEmpty ?? false)
                    Expanded(
                      flex: 2,
                      child: Image.network(
                        item.lable!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: colorScheme.surfaceContainerHighest,
                            child: Icon(
                              Icons.image_not_supported_rounded,
                              size: 48,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          );
                        },
                      ),
                    ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              item.title,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${parent == 'selling' ? item.sellprice : item.buyprice} DA',
                            style: Theme.of(context)
                                .textTheme
                                .titleSmall
                                ?.copyWith(
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isAvailable
                                    ? Icons.check_circle_outline_rounded
                                    : Icons.error_outline_rounded,
                                size: 16,
                                color: isAvailable
                                    ? Colors.green
                                    : colorScheme.error,
                              ),
                              const SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  'المخزون: ${item.quantity}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: isAvailable
                                            ? Colors.green
                                            : colorScheme.error,
                                      ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
