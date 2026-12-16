import 'package:flutter/material.dart';

class IconConstants {
  static final List<IconData> availableIcons = [
    // Food & Beverages - Unique and colorful
    Icons.local_drink, // water_bottle - Blue water bottle
    Icons.sports_bar, // soda_can - Red soda can
    Icons.emoji_food_beverage, // juice_box - Orange juice box
    Icons.local_cafe, // milk_bottle - White milk bottle
    Icons.coffee, // coffee_cup - Brown coffee cup
    Icons.emoji_food_beverage, // tea_cup - Green tea cup
    Icons.local_bar, // beer_bottle - Amber beer bottle
    Icons.wine_bar, // wine_bottle - Purple wine bottle
    Icons.local_drink, // energy_drink - Bright energy drink
    Icons.local_drink, // sports_drink - Blue sports drink
    Icons.restaurant, // hot_dog - Red hot dog
    Icons.local_pizza, // pizza - Orange pizza slice
    Icons.fastfood, // burger - Brown burger
    Icons.lunch_dining, // sandwich - Yellow sandwich
    Icons.icecream, // ice_cream - Pink ice cream
    Icons.cake, // cake - Pink cake
    Icons.bakery_dining, // bread - Golden bread
    Icons.breakfast_dining, // cereal - Yellow cereal
    Icons.restaurant, // chips - Orange chips
    Icons.cake, // candy - Pink candy
    Icons.cake, // chocolate - Brown chocolate
    Icons.forest, // nuts - Brown nuts
    
    // Containers - Distinct container types
    Icons.local_drink, // plastic_bottle - Clear plastic bottle
    Icons.local_drink, // glass_bottle - Green glass bottle
    Icons.local_drink, // aluminum_can - Silver aluminum can
    Icons.emoji_food_beverage, // paper_cup - White paper cup
    Icons.emoji_food_beverage, // styrofoam_cup - White styrofoam cup
    Icons.inventory_2, // metal_container - Silver metal container
    Icons.inventory_2, // plastic_container - Clear plastic container
    Icons.inventory_2, // glass_jar - Clear glass jar
    Icons.inventory_2, // tin_can - Silver tin can
    Icons.inventory_2, // cardboard_box - Brown cardboard box
    Icons.shopping_bag, // plastic_bag - Clear plastic bag
    Icons.shopping_bag, // paper_bag - Brown paper bag
    
    // Household - Cleaning and home items
    Icons.cleaning_services, // cleaning_spray - Blue cleaning spray
    Icons.cleaning_services, // detergent - Blue detergent
    Icons.cleaning_services, // soap - Pink soap
    Icons.cleaning_services, // shampoo - Purple shampoo
    Icons.medical_services, // toothpaste - White toothpaste
    Icons.cleaning_services, // tissue - White tissue
    Icons.cleaning_services, // paper_towel - White paper towel
    Icons.delete, // trash_bag - Black trash bag
    Icons.shopping_bag, // ziploc_bag - Clear ziploc bag
    Icons.inventory_2, // aluminum_foil - Silver aluminum foil
    Icons.inventory_2, // plastic_wrap - Clear plastic wrap
    Icons.battery_full, // batteries - Green batteries
    Icons.lightbulb, // light_bulb - Yellow light bulb
    
    // Electronics - Modern tech items
    Icons.phone_android, // phone - Blue smartphone
    Icons.laptop_mac, // laptop - Silver laptop
    Icons.tablet_android, // tablet - Black tablet
    Icons.headphones, // headphones - Black headphones
    Icons.power, // charger - Black charger
    Icons.cable, // cable - Black cable
    Icons.usb, // usb_drive - Blue USB drive
    Icons.memory, // memory_card - Black memory card
    Icons.battery_full, // battery - Green battery
    Icons.battery_full, // power_bank - Blue power bank
    
    // Clothing - Fashion items
    Icons.checkroom, // tshirt - Blue t-shirt
    Icons.checkroom, // jeans - Blue jeans
    Icons.checkroom, // shoes - Brown shoes
    Icons.checkroom, // hat - Red hat
    Icons.checkroom, // socks - White socks
    Icons.checkroom, // underwear - White underwear
    Icons.checkroom, // jacket - Black jacket
    Icons.checkroom, // dress - Pink dress
    Icons.checkroom, // shirt - White shirt
    Icons.checkroom, // pants - Black pants
    Icons.checkroom, // shorts - Blue shorts
    
    // General - Miscellaneous items
    Icons.category, // category - Blue category icon
    Icons.inventory_2, // inventory - Green inventory
    Icons.shopping_bag, // product - Orange shopping bag
    Icons.inventory_2, // item - Gray item
    Icons.inventory_2, // box - Brown box
    Icons.inventory_2, // package - Brown package
    Icons.card_giftcard, // gift - Red gift
    Icons.book, // book - Blue book
    Icons.book, // magazine - Red magazine
    Icons.book, // newspaper - Gray newspaper
    Icons.folder, // folder - Yellow folder
    Icons.description, // file - White file
    
    // Additional colorful icons
    Icons.label, // Label - Blue label
    Icons.tag, // Tag - Green tag
    Icons.star, // Star - Yellow star
    Icons.favorite, // Favorite - Red heart
    Icons.eco, // Eco/Green - Green leaf
    Icons.recycling, // Recycling - Green recycling
    Icons.water_drop, // Water drop - Blue water drop
    Icons.local_grocery_store, // Grocery - Green grocery store
    Icons.store, // Store - Blue store
    Icons.shopping_cart, // Shopping cart - Orange cart
    Icons.celebration, // Celebration - Pink celebration
    Icons.local_pharmacy, // Pharmacy - Green pharmacy
    Icons.medical_services, // Medical - Red medical
    Icons.house, // House - Brown house
    Icons.home, // Home - Blue home
    Icons.kitchen, // Kitchen - Orange kitchen
    Icons.bathroom, // Bathroom - Blue bathroom
    Icons.bedroom_parent, // Bedroom - Purple bedroom
    Icons.living, // Living room - Green living room
    Icons.garage, // Garage - Gray garage
    Icons.park, // Park - Green park
    Icons.beach_access, // Beach - Blue beach
    Icons.pool, // Pool - Blue pool
    Icons.fitness_center, // Fitness - Red fitness
    Icons.sports_soccer, // Sports - Green soccer
    Icons.sports_basketball, // Basketball - Orange basketball
    Icons.sports_tennis, // Tennis - Green tennis
    Icons.sports_esports, // Gaming - Purple gaming
    Icons.music_note, // Music - Purple music note
    Icons.movie, // Movie - Red movie
    Icons.tv, // TV - Black TV
    Icons.computer, // Computer - Gray computer
    Icons.camera_alt, // Camera - Black camera
    Icons.videocam, // Video camera - Black video camera
    Icons.school, // School - Blue school
    Icons.work, // Work - Blue work
    Icons.business, // Business - Blue business
    Icons.account_balance, // Bank - Green bank
    Icons.attach_money, // Money - Green money
    Icons.credit_card, // Credit card - Blue credit card
    Icons.receipt, // Receipt - White receipt
    Icons.receipt_long, // Long receipt - White long receipt
    Icons.point_of_sale, // POS - Blue POS
    Icons.qr_code, // QR code - Black QR code
    Icons.nfc, // NFC - Blue NFC
    Icons.bluetooth, // Bluetooth - Blue bluetooth
    Icons.wifi, // WiFi - Blue wifi
    Icons.signal_cellular_alt, // Signal - Green signal
    Icons.electric_bolt, // Electric - Yellow electric bolt
    Icons.flash_on, // Flash - Yellow flash
    Icons.fireplace, // Fireplace - Orange fireplace
    Icons.ac_unit, // AC - Blue AC
    Icons.thermostat, // Thermostat - Gray thermostat
    Icons.wb_sunny, // Sun - Yellow sun
    Icons.nights_stay, // Night - Blue night
    Icons.cloud, // Cloud - Gray cloud
    Icons.thunderstorm, // Storm - Gray storm
    Icons.umbrella, // Umbrella - Blue umbrella
    Icons.agriculture, // Agriculture - Green agriculture
    Icons.pets, // Pets - Brown pets
    Icons.pets_outlined, // Pets outline - Brown pets outline
    Icons.child_care, // Child care - Pink child care
    Icons.elderly, // Elderly - Gray elderly
    Icons.accessibility, // Accessibility - Blue accessibility
    Icons.wheelchair_pickup, // Wheelchair - Blue wheelchair
    Icons.medical_information, // Medical info - Red medical info
    Icons.emergency, // Emergency - Red emergency
    Icons.local_hospital, // Hospital - Red hospital
    Icons.psychology, // Psychology - Purple psychology
    Icons.visibility, // Vision - Blue vision
    Icons.hearing, // Hearing - Blue hearing
    Icons.favorite_border, // Heart outline - Red heart outline
    Icons.thumb_up, // Thumbs up - Green thumbs up
    Icons.thumb_down, // Thumbs down - Red thumbs down
    Icons.sentiment_satisfied, // Happy - Yellow happy
    Icons.sentiment_dissatisfied, // Sad - Blue sad
    Icons.sentiment_neutral, // Neutral - Gray neutral
    Icons.mood, // Mood - Yellow mood
    Icons.emoji_emotions, // Emotions - Yellow emotions
    Icons.emoji_nature, // Nature - Green nature
    Icons.emoji_objects, // Objects - Yellow objects
    Icons.emoji_people, // People - Yellow people
    Icons.emoji_transportation, // Transportation - Blue transportation
    Icons.emoji_events, // Events - Pink events
    Icons.emoji_flags, // Flags - Red flags
    Icons.emoji_symbols, // Symbols - Yellow symbols
  ];

  static const List<String> iconNames = [
    // Food & Beverages
    'water_bottle',
    'soda_can',
    'juice_box',
    'milk_bottle',
    'coffee_cup',
    'tea_cup',
    'beer_bottle',
    'wine_bottle',
    'energy_drink',
    'sports_drink',
    'hot_dog',
    'pizza',
    'burger',
    'sandwich',
    'ice_cream',
    'cake',
    'bread',
    'cereal',
    'chips',
    'candy',
    'chocolate',
    'nuts',
    
    // Containers
    'plastic_bottle',
    'glass_bottle',
    'aluminum_can',
    'paper_cup',
    'styrofoam_cup',
    'metal_container',
    'plastic_container',
    'glass_jar',
    'tin_can',
    'cardboard_box',
    'plastic_bag',
    'paper_bag',
    
    // Household
    'cleaning_spray',
    'detergent',
    'soap',
    'shampoo',
    'toothpaste',
    'tissue',
    'paper_towel',
    'trash_bag',
    'ziploc_bag',
    'aluminum_foil',
    'plastic_wrap',
    'batteries',
    'light_bulb',
    
    // Electronics
    'phone',
    'laptop',
    'tablet',
    'headphones',
    'charger',
    'cable',
    'usb_drive',
    'memory_card',
    'battery',
    'power_bank',
    
    // Clothing
    'tshirt',
    'jeans',
    'shoes',
    'hat',
    'socks',
    'underwear',
    'jacket',
    'dress',
    'shirt',
    'pants',
    'shorts',
    
    // General
    'category',
    'inventory',
    'product',
    'item',
    'box',
    'package',
    'gift',
    'book',
    'magazine',
    'newspaper',
    'folder',
    'file',
    
    // Additional icons
    'label',
    'tag',
    'star',
    'favorite',
    'eco',
    'recycling',
    'water_drop',
    'local_grocery_store',
    'store',
    'shopping_cart',
    'celebration',
    'local_pharmacy',
    'medical_services',
    'house',
    'home',
    'kitchen',
    'bathroom',
    'bedroom_parent',
    'living',
    'garage',
    'park',
    'beach_access',
    'pool',
    'fitness_center',
    'sports_soccer',
    'sports_basketball',
    'sports_tennis',
    'sports_esports',
    'music_note',
    'movie',
    'tv',
    'computer',
    'camera_alt',
    'videocam',
    'school',
    'work',
    'business',
    'account_balance',
    'attach_money',
    'credit_card',
    'receipt',
    'receipt_long',
    'point_of_sale',
    'qr_code',
    'nfc',
    'bluetooth',
    'wifi',
    'signal_cellular_alt',
    'electric_bolt',
    'flash_on',
    'fireplace',
    'ac_unit',
    'thermostat',
    'wb_sunny',
    'nights_stay',
    'cloud',
    'thunderstorm',
    'umbrella',
    'agriculture',
    'pets',
    'pets_outlined',
    'child_care',
    'elderly',
    'accessibility',
    'wheelchair_pickup',
    'medical_information',
    'emergency',
    'local_hospital',
    'psychology',
    'visibility',
    'hearing',
    'favorite_border',
    'thumb_up',
    'thumb_down',
    'sentiment_satisfied',
    'sentiment_dissatisfied',
    'sentiment_neutral',
    'mood',
    'emoji_emotions',
    'emoji_nature',
    'emoji_objects',
    'emoji_people',
    'emoji_transportation',
    'emoji_events',
    'emoji_flags',
    'emoji_symbols',
  ];

  static IconData getIconByName(String iconName) {
    final index = iconNames.indexOf(iconName);
    if (index != -1 && index < availableIcons.length) {
      return availableIcons[index];
    }
    return Icons.category; // Default icon
  }

  static String getIconName(IconData icon) {
    final index = availableIcons.indexOf(icon);
    if (index != -1 && index < iconNames.length) {
      return iconNames[index];
    }
    return 'category'; // Default icon name
  }

  static List<String> getAllIconNames() {
    return List.from(iconNames);
  }
} 