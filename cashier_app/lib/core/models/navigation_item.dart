import 'package:flutter/material.dart';

class NavigationItem {
  final String title;
  final String route;
  final IconData icon;
  final Color color;

  const NavigationItem({
    required this.title,
    required this.route,
    required this.icon,
    required this.color,
  });

  // Predefined navigation items
  static const List<NavigationItem> defaultItems = [
    NavigationItem(
      title: 'Home',
      route: '/home',
      icon: Icons.home,
      color: Colors.blue,
    ),
    NavigationItem(
      title: 'Income',
      route: '/income',
      icon: Icons.trending_up,
      color: Colors.green,
    ),
    NavigationItem(
      title: 'Stock',
      route: '/stock',
      icon: Icons.inventory,
      color: Colors.orange,
    ),
    NavigationItem(
      title: 'Clients',
      route: '/clients',
      icon: Icons.people,
      color: Colors.purple,
    ),
    NavigationItem(
      title: 'Statistics',
      route: '/stats',
      icon: Icons.analytics,
      color: Colors.red,
    ),
  ];

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NavigationItem && other.route == route;
  }

  @override
  int get hashCode => route.hashCode;

  @override
  String toString() {
    return 'NavigationItem(title: $title, route: $route)';
  }
} 