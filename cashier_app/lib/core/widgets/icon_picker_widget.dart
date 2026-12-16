import 'package:flutter/material.dart';
import '../constants/icon_constants.dart';

class IconPickerWidget extends StatefulWidget {
  final String selectedIconName;
  final Function(String iconName) onIconSelected;
  final bool showSearch;

  const IconPickerWidget({
    Key? key,
    required this.selectedIconName,
    required this.onIconSelected,
    this.showSearch = true,
  }) : super(key: key);

  @override
  State<IconPickerWidget> createState() => _IconPickerWidgetState();
}

class _IconPickerWidgetState extends State<IconPickerWidget> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedCategory = 'All';

  // Categories for better organization
  final Map<String, List<String>> _categories = {
    'All': [],
    'Food & Beverages': [
      'water_bottle', 'soda_can', 'juice_box', 'milk_bottle', 'coffee_cup',
      'tea_cup', 'beer_bottle', 'wine_bottle', 'energy_drink', 'sports_drink',
      'hot_dog', 'pizza', 'burger', 'sandwich', 'ice_cream', 'cake',
      'bread', 'cereal', 'chips', 'candy', 'chocolate', 'nuts'
    ],
    'Containers': [
      'plastic_bottle', 'glass_bottle', 'aluminum_can', 'paper_cup',
      'styrofoam_cup', 'metal_container', 'plastic_container', 'glass_jar',
      'tin_can', 'cardboard_box', 'plastic_bag', 'paper_bag'
    ],
    'Household': [
      'cleaning_spray', 'detergent', 'soap', 'shampoo', 'toothpaste',
      'tissue', 'paper_towel', 'trash_bag', 'ziploc_bag', 'aluminum_foil',
      'plastic_wrap', 'batteries', 'light_bulb'
    ],
    'Electronics': [
      'phone', 'laptop', 'tablet', 'headphones', 'charger', 'cable',
      'usb_drive', 'memory_card', 'battery', 'power_bank'
    ],
    'Clothing': [
      'tshirt', 'jeans', 'shoes', 'hat', 'socks', 'underwear',
      'jacket', 'dress', 'shirt', 'pants', 'shorts'
    ],
    'General': [
      'category', 'inventory', 'product', 'item', 'box', 'package',
      'gift', 'book', 'magazine', 'newspaper', 'folder', 'file'
    ],
  };

  @override
  void initState() {
    super.initState();
    // Initialize 'All' category with all icons
    _categories['All'] = IconConstants.getAllIconNames();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<String> get _filteredIcons {
    List<String> icons = _categories[_selectedCategory] ?? [];
    
    if (_searchQuery.isNotEmpty) {
      icons = icons.where((iconName) =>
        iconName.toLowerCase().contains(_searchQuery.toLowerCase())
      ).toList();
    }
    
    return icons;
  }

  // Get custom color for specific icons to make them more colorful
  Color _getIconColor(String iconName) {
    switch (iconName) {
      // Food & Beverages - Warm colors
      case 'water_bottle':
        return Colors.blue[400]!;
      case 'soda_can':
        return Colors.red[400]!;
      case 'juice_box':
        return Colors.orange[400]!;
      case 'milk_bottle':
        return Colors.white;
      case 'coffee_cup':
        return Colors.brown[400]!;
      case 'tea_cup':
        return Colors.green[400]!;
      case 'beer_bottle':
        return Colors.amber[400]!;
      case 'wine_bottle':
        return Colors.purple[400]!;
      case 'energy_drink':
        return Colors.pink[400]!;
      case 'sports_drink':
        return Colors.cyan[400]!;
      case 'hot_dog':
        return Colors.red[300]!;
      case 'pizza':
        return Colors.orange[300]!;
      case 'burger':
        return Colors.brown[300]!;
      case 'sandwich':
        return Colors.yellow[600]!;
      case 'ice_cream':
        return Colors.pink[300]!;
      case 'cake':
        return Colors.pink[200]!;
      case 'bread':
        return Colors.amber[300]!;
      case 'cereal':
        return Colors.yellow[500]!;
      case 'chips':
        return Colors.orange[300]!;
      case 'candy':
        return Colors.pink[200]!;
      case 'chocolate':
        return Colors.brown[300]!;
      case 'nuts':
        return Colors.brown[400]!;
      
      // Containers - Metallic and neutral colors
      case 'plastic_bottle':
        return Colors.blue[200]!;
      case 'glass_bottle':
        return Colors.green[300]!;
      case 'aluminum_can':
        return Colors.grey[400]!;
      case 'paper_cup':
        return Colors.white;
      case 'styrofoam_cup':
        return Colors.grey[200]!;
      case 'metal_container':
        return Colors.grey[500]!;
      case 'plastic_container':
        return Colors.blue[100]!;
      case 'glass_jar':
        return Colors.blue[200]!;
      case 'tin_can':
        return Colors.grey[400]!;
      case 'cardboard_box':
        return Colors.brown[300]!;
      case 'plastic_bag':
        return Colors.blue[100]!;
      case 'paper_bag':
        return Colors.brown[200]!;
      
      // Household - Clean and fresh colors
      case 'cleaning_spray':
        return Colors.blue[300]!;
      case 'detergent':
        return Colors.blue[400]!;
      case 'soap':
        return Colors.pink[200]!;
      case 'shampoo':
        return Colors.purple[300]!;
      case 'toothpaste':
        return Colors.white;
      case 'tissue':
        return Colors.white;
      case 'paper_towel':
        return Colors.white;
      case 'trash_bag':
        return Colors.grey[800]!;
      case 'ziploc_bag':
        return Colors.blue[100]!;
      case 'aluminum_foil':
        return Colors.grey[300]!;
      case 'plastic_wrap':
        return Colors.blue[50]!;
      case 'batteries':
        return Colors.green[400]!;
      case 'light_bulb':
        return Colors.yellow[400]!;
      
      // Electronics - Modern tech colors
      case 'phone':
        return Colors.blue[500]!;
      case 'laptop':
        return Colors.grey[600]!;
      case 'tablet':
        return Colors.grey[700]!;
      case 'headphones':
        return Colors.black;
      case 'charger':
        return Colors.grey[800]!;
      case 'cable':
        return Colors.grey[700]!;
      case 'usb_drive':
        return Colors.blue[400]!;
      case 'memory_card':
        return Colors.grey[800]!;
      case 'battery':
        return Colors.green[500]!;
      case 'power_bank':
        return Colors.blue[500]!;
      
      // Clothing - Fashion colors
      case 'tshirt':
        return Colors.blue[400]!;
      case 'jeans':
        return Colors.blue[600]!;
      case 'shoes':
        return Colors.brown[400]!;
      case 'hat':
        return Colors.red[400]!;
      case 'socks':
        return Colors.white;
      case 'underwear':
        return Colors.white;
      case 'jacket':
        return Colors.grey[800]!;
      case 'dress':
        return Colors.pink[300]!;
      case 'shirt':
        return Colors.white;
      case 'pants':
        return Colors.grey[700]!;
      case 'shorts':
        return Colors.blue[400]!;
      
      // General - Mixed colors
      case 'category':
        return Colors.blue[500]!;
      case 'inventory':
        return Colors.green[500]!;
      case 'product':
        return Colors.orange[500]!;
      case 'item':
        return Colors.grey[500]!;
      case 'box':
        return Colors.brown[400]!;
      case 'package':
        return Colors.brown[300]!;
      case 'gift':
        return Colors.red[400]!;
      case 'book':
        return Colors.blue[400]!;
      case 'magazine':
        return Colors.red[300]!;
      case 'newspaper':
        return Colors.grey[400]!;
      case 'folder':
        return Colors.yellow[500]!;
      case 'file':
        return Colors.white;
      
      // Additional colorful icons
      case 'label':
        return Colors.blue[400]!;
      case 'tag':
        return Colors.green[400]!;
      case 'star':
        return Colors.yellow[500]!;
      case 'favorite':
        return Colors.red[400]!;
      case 'eco':
        return Colors.green[500]!;
      case 'recycling':
        return Colors.green[600]!;
      case 'water_drop':
        return Colors.blue[400]!;
      case 'local_grocery_store':
        return Colors.green[500]!;
      case 'store':
        return Colors.blue[500]!;
      case 'shopping_cart':
        return Colors.orange[500]!;
      case 'celebration':
        return Colors.pink[400]!;
      case 'local_pharmacy':
        return Colors.green[500]!;
      case 'medical_services':
        return Colors.red[500]!;
      case 'house':
        return Colors.brown[400]!;
      case 'home':
        return Colors.blue[500]!;
      case 'kitchen':
        return Colors.orange[400]!;
      case 'bathroom':
        return Colors.blue[400]!;
      case 'bedroom_parent':
        return Colors.purple[400]!;
      case 'living':
        return Colors.green[400]!;
      case 'garage':
        return Colors.grey[500]!;
      case 'park':
        return Colors.green[500]!;
      case 'beach_access':
        return Colors.blue[400]!;
      case 'pool':
        return Colors.blue[300]!;
      case 'fitness_center':
        return Colors.red[500]!;
      case 'sports_soccer':
        return Colors.green[500]!;
      case 'sports_basketball':
        return Colors.orange[500]!;
      case 'sports_tennis':
        return Colors.green[400]!;
      case 'sports_esports':
        return Colors.purple[500]!;
      case 'music_note':
        return Colors.purple[400]!;
      case 'movie':
        return Colors.red[400]!;
      case 'tv':
        return Colors.black;
      case 'computer':
        return Colors.grey[600]!;
      case 'camera_alt':
        return Colors.black;
      case 'videocam':
        return Colors.black;
      case 'school':
        return Colors.blue[500]!;
      case 'work':
        return Colors.blue[600]!;
      case 'business':
        return Colors.blue[700]!;
      case 'account_balance':
        return Colors.green[600]!;
      case 'attach_money':
        return Colors.green[500]!;
      case 'credit_card':
        return Colors.blue[600]!;
      case 'receipt':
        return Colors.white;
      case 'receipt_long':
        return Colors.white;
      case 'point_of_sale':
        return Colors.blue[500]!;
      case 'qr_code':
        return Colors.black;
      case 'nfc':
        return Colors.blue[500]!;
      case 'bluetooth':
        return Colors.blue[500]!;
      case 'wifi':
        return Colors.blue[500]!;
      case 'signal_cellular_alt':
        return Colors.green[500]!;
      case 'electric_bolt':
        return Colors.yellow[500]!;
      case 'flash_on':
        return Colors.yellow[400]!;
      case 'fireplace':
        return Colors.orange[400]!;
      case 'ac_unit':
        return Colors.blue[400]!;
      case 'thermostat':
        return Colors.grey[500]!;
      case 'wb_sunny':
        return Colors.yellow[500]!;
      case 'nights_stay':
        return Colors.blue[600]!;
      case 'cloud':
        return Colors.grey[400]!;
      case 'thunderstorm':
        return Colors.grey[600]!;
      case 'umbrella':
        return Colors.blue[400]!;
      case 'agriculture':
        return Colors.green[600]!;
      case 'pets':
        return Colors.brown[400]!;
      case 'pets_outlined':
        return Colors.brown[300]!;
      case 'child_care':
        return Colors.pink[300]!;
      case 'elderly':
        return Colors.grey[500]!;
      case 'accessibility':
        return Colors.blue[500]!;
      case 'wheelchair_pickup':
        return Colors.blue[600]!;
      case 'medical_information':
        return Colors.red[500]!;
      case 'emergency':
        return Colors.red[600]!;
      case 'local_hospital':
        return Colors.red[500]!;
      case 'psychology':
        return Colors.purple[500]!;
      case 'visibility':
        return Colors.blue[500]!;
      case 'hearing':
        return Colors.blue[500]!;
      case 'favorite_border':
        return Colors.red[400]!;
      case 'thumb_up':
        return Colors.green[500]!;
      case 'thumb_down':
        return Colors.red[500]!;
      case 'sentiment_satisfied':
        return Colors.yellow[500]!;
      case 'sentiment_dissatisfied':
        return Colors.blue[500]!;
      case 'sentiment_neutral':
        return Colors.grey[500]!;
      case 'mood':
        return Colors.yellow[400]!;
      case 'emoji_emotions':
        return Colors.yellow[400]!;
      case 'emoji_nature':
        return Colors.green[500]!;
      case 'emoji_objects':
        return Colors.yellow[400]!;
      case 'emoji_people':
        return Colors.yellow[400]!;
      case 'emoji_transportation':
        return Colors.blue[500]!;
      case 'emoji_events':
        return Colors.pink[400]!;
      case 'emoji_flags':
        return Colors.red[500]!;
      case 'emoji_symbols':
        return Colors.yellow[400]!;
      
      default:
        return Colors.grey[600]!;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Search and Category Filter
        if (widget.showSearch) ...[
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Search Bar
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search icons...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _searchQuery = '';
                              });
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.grey[50],
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                ),
                
                const SizedBox(height: 12),
                
                // Category Filter
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _categories.keys.map((category) {
                      final isSelected = category == _selectedCategory;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(category),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              _selectedCategory = category;
                            });
                          },
                          selectedColor: Theme.of(context).primaryColor.withOpacity(0.2),
                          checkmarkColor: Theme.of(context).primaryColor,
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        ],
        
        // Icons Grid
        Expanded(
          child: _filteredIcons.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.search_off,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No icons found',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Try adjusting your search or category filter',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[500],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1,
                  ),
                  itemCount: _filteredIcons.length,
                  itemBuilder: (context, index) {
                    final iconName = _filteredIcons[index];
                    final isSelected = iconName == widget.selectedIconName;
                    
                    return InkWell(
                      onTap: () => widget.onIconSelected(iconName),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Theme.of(context).primaryColor.withOpacity(0.1)
                              : Colors.grey[50],
                          border: Border.all(
                            color: isSelected
                                ? Theme.of(context).primaryColor
                                : Colors.grey[300]!,
                            width: isSelected ? 2 : 1,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              IconConstants.getIconByName(iconName),
                              size: 32,
                              color: _getIconColor(iconName),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              iconName.replaceAll('_', ' ').toUpperCase(),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                                color: isSelected
                                    ? Theme.of(context).primaryColor
                                    : Colors.grey[600],
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
} 